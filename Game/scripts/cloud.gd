extends Sprite2D

var speed = 50

func _ready():
	texture = load("res://assets/Scenery/cloud%s.png" % randi_range(1, 4))

func _process(delta: float) -> void:
	position.x += speed * delta

func _screen_exited() -> void:
	queue_free()
