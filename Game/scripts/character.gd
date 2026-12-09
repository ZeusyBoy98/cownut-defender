extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var shape = $CollisionShape2D
@onready var hurt = $Area2D/CollisionShape2D
@onready var hurtArea = $Area2D
@onready var camera = $Camera2D
@onready var marker = $Marker2D

@onready var fuelGauge = $"/root/Root/CanvasLayer/HUD/Fuel"
@onready var ammoGuage = $"/root/Root/CanvasLayer/HUD/Ammo"
@onready var speedo = $"/root/Root/CanvasLayer/HUD/Speed"
@onready var altimetre = $"/root/Root/CanvasLayer/HUD/Altitude"
@onready var levelMetre = $"../CanvasLayer/HUD/Level"

@onready var shopTip = $"/root/Root/CanvasLayer/ShopTip"
@onready var shop = $"/root/Root/CanvasLayer/Shop"

@onready var menu = $"../CanvasLayer/Menu"
@onready var death = $"../CanvasLayer/Menu/Death"

@onready var win = $"../CanvasLayer/Win"

@export var airliner: SpriteFrames
@export var jet: SpriteFrames
@export var rocket: SpriteFrames

@export var bullet: PackedScene
@export var flySpeed = 2000
@export var pitchSpeed = 2
@export var acceleration = 1000
@export var brake = 2000
@export var friction = 750
@export var drag = 750
@export var fireRate = 0.15

@export var rocketThrust = 3000
@export var rocketTurnSpeed = 3
@export var rocketMaxSpeed = 4000

var facing = 1
var grounded = false
var gearDown = true
var braking = false
var hittable = true
var shoppable = false
var shopOpen = false

var fuelBurn = 2.5
var fuel = 200
var fuelCollected = 0
var ammo = 10
var rhinoLevel = 1

var collectionEfficiency = 1
var piercing = false
var multishot = false

var baseZoom = 2

var plane = 1
var boosts = [1, 1.25, 1.5, 1.75, 5]
var armour = [1, 1, 0.5, 1, 0]
var fireCooldown = 0

var worldWidth = 4096

var won = false

func _ready() -> void:
	gear()

func gear() -> void:
	shape.shape.size = Vector2(51, 22) if gearDown else Vector2(51, 16)
	hurt.shape.size = Vector2(51, 22) if gearDown else Vector2(51, 16)
	shape.position = Vector2(8.0 * facing, 14.5 if gearDown else 6.5)
	hurt.position = Vector2(8.0 * facing, 14.5 if gearDown else 6.5)
	sprite.play(&"gear_down" if gearDown else &"gear_up")

func _physics_process(delta: float) -> void:
	if fuel < 1:
		menu.show()
		death.show()
		get_tree().paused = true
	
	if shoppable:
		shopTip.show()
		if Input.is_action_just_pressed("interact"):
			shopOpen = not shopOpen
			if shopOpen:
				shop.show()
				shop.refresh()
			else:
				shop.hide()
	else:
		shopTip.hide()
		shop.hide()
	
	if Input.is_action_just_pressed("gear") and plane != 4:
		gearDown = not gearDown
		gear()
	
	braking = Input.is_action_pressed("brake")
	if braking:
		velocity = velocity.move_toward(get_gravity(), delta * brake)
	
	fireCooldown -= delta
	var tryShoot = Input.is_action_pressed("shoot") if plane == 3 else Input.is_action_just_pressed("shoot")
	if tryShoot and fireCooldown <= 0 and ammo > 0:
		fireCooldown = fireRate
		ammo -= 1
		var angles = [-15, 0, 15] if multishot else [0]
		for angle in angles:
			var donut = bullet.instantiate()
			donut.global_position = marker.global_position
			donut.velocity = Vector2(facing, 0).rotated(rotation + deg_to_rad(angle)) * donut.speed + velocity
			donut.splits = 10 if plane == 3 else 0
			get_tree().current_scene.add_child.call_deferred(donut)
	
	if plane == 4:
		rocket_controls(delta)
	else:
		plane_controls(delta)
	
	if global_position.x < 0:
		global_position.x += worldWidth
		reset_physics_interpolation()
	elif global_position.x > worldWidth:
		global_position.x -= worldWidth
		reset_physics_interpolation()
	
	if hittable:
		for body in hurtArea.get_overlapping_bodies():
			if body.is_in_group("rhinos"):
				hit(body)
				break

	move_and_slide()
	
	grounded = false
	for collision in get_slide_collision_count():
		if get_slide_collision(collision).get_normal().dot(Vector2.UP) > 0.7:
			grounded = true
			break
	
	fuelGauge.text = "Fuel: " + str(roundi(fuel))
	ammoGuage.text = "Ammo: " + str(ammo)
	altimetre.text = "Altitude: " + str(max(0, roundi(-global_position.y + 8.18)))
	speedo.text = "Speed: " + str(roundi(get_real_velocity().length()))
	levelMetre.text = "Rhino Level: " + str(rhinoLevel)
	
	check_win()

func plane_controls(delta: float):
	var dir = Input.get_axis("ui_left", "ui_right")
	var flying = dir != 0.0 and fuel > 0 and hittable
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
	
	var boosting = flying and Input.is_action_pressed("boost")
	
	if flying:
		var topSpeed = flySpeed * (boosts[plane] if boosting else 1)
		var topAcceleration = acceleration * (boosts[plane] if boosting else 1)
		var target = Vector2(facing, 0).rotated(rotation) * topSpeed
		if !braking:
			velocity = velocity.move_toward(target, delta * topAcceleration)
		if not grounded:
			fuel -= fuelBurn * (1.0 / plane) * delta * (1.5 if boosting else 1)
	else:
		velocity += get_gravity() * delta
		velocity.y = minf(velocity.y, 400)
		velocity.x = move_toward(velocity.x, 0.0, drag * delta)
		if grounded:
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)

func rocket_controls(delta):
	rotation += Input.get_axis("ui_left", "ui_right") * rocketTurnSpeed * delta
	
	var thrusting = Input.is_action_pressed("ui_up") and fuel > 0 and hittable
	var boosting = thrusting and Input.is_action_pressed("boost")
	var boost = boosts[plane] if boosting else 1
	
	velocity += get_gravity() * delta
	if thrusting:
		velocity += Vector2.UP.rotated(rotation) * rocketThrust * boost * delta
		if not grounded:
			fuel -= fuelBurn * (1.0 / plane) * delta
	elif grounded:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	
	velocity = velocity.limit_length(rocketMaxSpeed * boost)

func _process(delta: float) -> void:
	var half = get_viewport_rect().size / camera.zoom / 2
	var v = velocity / flySpeed
	v = Vector2(clampf(v.x, -1, 1), clampf(v.y, -1, 1))
	var lead = v * half * Vector2(0.6, 0.4)
	camera.offset = camera.offset.lerp(lead, 4 * delta)
	
	var zoom = remap(clampf(velocity.length(), 0, flySpeed), 0, flySpeed, baseZoom, baseZoom * 0.7)
	camera.zoom = camera.zoom.lerp(Vector2(zoom, zoom), 2 * delta)

func _on_hurt(body: Node2D) -> void:
	if body is TileMapLayer:
		shoppable = true

func hit(body: Node2D) -> void:
	var away = global_position - body.global_position
	if grounded or away.y > 0.5:
		away = Vector2(signf(away.x) if away.x != 0 else -facing, -0.3)
	
	body.knock(-away.normalized())
	velocity = away.normalized() * (1500 if body.level < 3 else 2500) * armour[plane]
	
	hittable = false
	var damage = [0, 50, 100, 250, 500][body.level]
	fuel -= damage * armour[plane]
	
	modulate = Color(1, 0, 0)
	await get_tree().create_timer(1, false).timeout
	modulate = Color(1, 1, 1)
	hittable = true

func _on_area_exit(body: Node2D) -> void:
	if body is TileMapLayer:
		shoppable = false
		shopOpen = false

func check_win():
	if !won:
		var altitude = -global_position.y + 8.18
		var topSpeed = rocketMaxSpeed * boosts[4]
		if altitude >= 100000 and Input.is_action_pressed("boost") and velocity.length() >= topSpeed * 0.95:
			won = true
			get_tree().paused = true
			win.show()
