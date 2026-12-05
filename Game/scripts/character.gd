extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var shape = $CollisionShape2D
@onready var hurt = $Area2D/CollisionShape2D
@onready var marker = $Marker2D
@onready var fuelGauge = $"/root/Root/CanvasLayer/HUD/Fuel"
@onready var speedo = $"/root/Root/CanvasLayer/HUD/Speed"
@onready var altimetre = $"/root/Root/CanvasLayer/HUD/Altitude"
@onready var shopTip = $"/root/Root/CanvasLayer/ShopTip"
@onready var shop = $"/root/Root/CanvasLayer/Shop"

@export var bullet: PackedScene
@export var flySpeed = 2000
@export var pitchSpeed = 2
@export var acceleration = 1000
@export var brake = 2000
@export var friction = 750
@export var drag = 750

var lastFacing = 1
var facing = 1
var gearDown = true
var braking = false
var hittable = true
var shoppable = false
var shopOpen = false

var fuelBurn = 1
var fuel = 200
var fuelCollected = 0
var collectionEfficiency = 1

var worldWidth = 4096

func _ready() -> void:
	gear()

func gear() -> void:
	shape.shape.size = Vector2(51, 22) if gearDown else Vector2(51, 16)
	hurt.shape.size = Vector2(51, 22) if gearDown else Vector2(51, 16)
	shape.position = Vector2(8.0 * facing, 14.5 if gearDown else 6.5)
	hurt.position = Vector2(8.0 * facing, 14.5 if gearDown else 6.5)
	sprite.play(&"gear_down" if gearDown else &"gear_up")

func _physics_process(delta: float) -> void:
	if shoppable:
		shopTip.show()
		if Input.is_action_just_pressed("interact"):
			shopOpen = not shopOpen
			if shopOpen:
				shop.show()
			else:
				shop.hide()
	else:
		shopTip.hide()
		shop.hide()
	
	if Input.is_action_just_pressed("gear"):
		gearDown = not gearDown
		gear()
	
	braking = Input.is_action_pressed("brake")
	if braking:
		velocity = velocity.move_toward(get_gravity(), delta * brake)
	
	if Input.is_action_just_pressed("shoot"):
		if fuel > 10:
			var donut = bullet.instantiate()
			
			donut.global_position = marker.global_position
			donut.direction = Vector2(facing, 0).rotated(rotation)
			
			get_tree().current_scene.add_child.call_deferred(donut)

	var dir = Input.get_axis("ui_left", "ui_right")
	var flying = dir != 0.0 and fuel > 0
	if dir != 0:
		facing = 1 if dir > 0 else -1
		sprite.flip_h = (facing == -1)
		shape.position.x = 8 * facing
		hurt.position.x = 8 * facing
		marker.position.x = 84 * facing
	
	var pitchDir = Input.get_axis("ui_up", "ui_down")
	#if pitchDir == 0.0:
	#	pitchDir = -0.5 if flying else 0.5
	
	rotation = lerp_angle(rotation, pitchDir * facing, minf(delta * pitchSpeed, 1.0))

	if flying:
		var target = Vector2(facing, 0).rotated(rotation) * flySpeed
		if !braking:
			velocity = velocity.move_toward(target, delta * acceleration)
		fuel -= fuelBurn * delta
	else:
		velocity += get_gravity() * delta
		velocity.y = minf(velocity.y, 400)
		velocity.x = move_toward(velocity.x, 0.0, drag * delta)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	
	# Boost code INOP
	#if facing != lastFacing:
	#	if flySpeed < 4000:
	#		flySpeed *= 1.2
	#	lastFacing = facing
	#else:
	#	if flySpeed > 2000:
	#		await get_tree().create_timer(0.1).timeout
	#		flySpeed *= 0.8
	
	if global_position.x < 0:
		global_position.x += worldWidth
	elif global_position.x > worldWidth:
		global_position.x -= worldWidth

	move_and_slide()
	
	fuelGauge.text = "Fuel: " + str(roundi(fuel))
	altimetre.text = "Altitude: " + str(max(0, roundi(-global_position.y + 8.18)))
	speedo.text = "Speed: " + str(roundi(get_real_velocity().length()))


func _on_hurt(body: Node2D) -> void:
	if body.is_in_group("rhinos") && hittable:
		var away = global_position - body.global_position
		if away.x > worldWidth / 2:
			away.x -= worldWidth
		elif away.x < -worldWidth / 2:
			away.x += worldWidth
		velocity = away.normalized() * 1500
		
		hittable = false
		fuel -= 50
		modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.5).timeout
		modulate = Color(1, 1, 1)
		hittable = true
	elif body is TileMapLayer:
		shoppable = true


func _on_area_exit(body: Node2D) -> void:
	if body is TileMapLayer:
		shoppable = false
		shopOpen = false
