extends Area2D

@onready var nut = get_node("/root/Root/Nut")

@export var speed = 3000

var direction = Vector2.RIGHT
var worldWidth = 4096

func _ready() -> void:
	await get_tree().create_timer(3).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += direction * delta * speed
	
	if global_position.x < 0:
		global_position.x += worldWidth
	elif global_position.x > worldWidth:
		global_position.x -= worldWidth

func _on_area_entered(area: Area2D) -> void:
	var collect = 20 * area.get_parent().scale.x * nut.collectionEfficiency
	nut.fuel += collect
	nut.fuelCollected += collect
	if not nut.piercing:
		queue_free()
