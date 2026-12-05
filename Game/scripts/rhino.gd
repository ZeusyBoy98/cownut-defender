extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var spawner = get_node("/root/Root/RhinoSpawner")
@onready var nut = $"../../Nut"

@export var flySpeed = 250

var worldWidth = 4096
var chosen = Vector2(randi_range(0, 4096), randi_range(-1024, -4096))

func _ready():
	sprite.play("default")

func _physics_process(delta: float) -> void:
	var playerDistance = nut.global_position - global_position
	
	if playerDistance.x > worldWidth / 2:
		playerDistance.x -= worldWidth
	elif playerDistance.x < -worldWidth / 2:
		playerDistance.x += worldWidth
	
	if playerDistance.length() < 1024:
		# global_position = global_position.move_toward(global_position + playerDistance, delta * flySpeed)
		velocity = playerDistance.normalized() * flySpeed
	else:
		if global_position == chosen:
			chosen = Vector2(randi_range(0, 4096), randi_range(-1024, -4096))
		else:
			var chosenDistance = chosen - global_position
			velocity = chosenDistance.normalized() * flySpeed
	
	if global_position.x < 0:
		global_position.x += worldWidth
	elif global_position.x > worldWidth:
		global_position.x -= worldWidth
	
	move_and_slide()


func _on_hurt(area: Area2D) -> void:
	if area.is_in_group("bullet"):
		spawner.total -= 1
		queue_free()
