extends Area2D

@onready var nut = get_node("/root/Root/Nut")

@export var speed = 3000

@export var splitSpread = 40
var splits = 0

var velocity = Vector2.ZERO
var worldWidth = 4096

func _ready() -> void:
	if splits > 0:
		await get_tree().create_timer(0.12).timeout
		split()
		return
	await get_tree().create_timer(3).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += velocity * delta
	
	if absf(global_position.x - nut.global_position.x) > worldWidth / 2:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if not nut.piercing:
		queue_free()

func split():
	var donut = load("res://scenes/bullet.tscn")
	for i in splits:
		var single = donut.instantiate()
		var angle = i / float(splits - 1) - 0.5
		single.velocity = velocity.rotated(deg_to_rad(splitSpread) * angle)
		single.global_position = global_position
		single.scale = scale * 0.5
		get_parent().add_child.call_deferred(single)
	queue_free()
