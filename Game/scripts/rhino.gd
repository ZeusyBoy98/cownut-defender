extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var spawner = get_node("/root/Root/RhinoSpawner")
@onready var nut = $"../../Nut"

@export var flySpeed = 250
@export var minAltitude = 1024

var dead = false

var knockback = 0

var worldWidth = 4096
var chosen = Vector2(randi_range(0, 4096), randi_range(-1024, -4096))

var level = 1
var speeds = [1, 1, 1.2, 1.5, 2]

func _ready():
	sprite.play("default")

func _physics_process(delta: float) -> void:
	if knockback > 0:
		knockback -= delta
		velocity = velocity.move_toward(Vector2.ZERO, 1500 * delta)
	else:
		var playerDistance = nut.global_position - global_position
		
		var floorY = 8.18 - minAltitude
		var target = nut.global_position
		target.y = minf(target.y, floorY)
		var targetDistance = target - global_position
		
		if nut.global_position.y < floorY and playerDistance.length() < (1024 + level * 250):
			velocity = (targetDistance / delta).limit_length(flySpeed * speeds[level])
		else:
			var chosenDistance = chosen - global_position
			chosenDistance.x = wrapf(chosenDistance.x, -worldWidth / 2.0, worldWidth / 2.0)
			if chosenDistance.length() < 50:
				chosen = Vector2(randi_range(0, 4096), randi_range(-1024, -4096))
			else:
				velocity = chosenDistance.normalized() * (flySpeed * speeds[level])
		
	var distancex = global_position.x - nut.global_position.x
	if distancex > worldWidth / 2:
		global_position.x -= worldWidth
		reset_physics_interpolation()
	elif distancex < -worldWidth / 2:
		global_position.x += worldWidth
		reset_physics_interpolation()
	
	move_and_slide()

func _on_hurt(area: Area2D) -> void:
	if not dead and area.is_in_group("bullet"):
		dead = true
		var collect = 20 * scale.x * nut.collectionEfficiency
		nut.fuel += collect
		nut.fuelCollected += collect
		spawner.total -= 1
		queue_free()

func knock(direction: Vector2):
	velocity = direction * 1200
	knockback = 0.6
