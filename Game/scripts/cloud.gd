extends Sprite2D

@onready var nut = get_node("/root/Root/Nut")

var speed = 50

var worldWidth = 4096

func _ready():
	texture = load("res://assets/Scenery/cloud%s.png" % randi_range(1, 4))

func _process(delta: float) -> void:
	position.x += speed * delta
	
	var distancex = global_position.x - nut.global_position.x
	if distancex > worldWidth / 2:
		global_position.x -= worldWidth
	elif distancex < -worldWidth / 2:
		global_position.x += worldWidth

func _screen_exited() -> void:
	queue_free()
