extends Node2D

@export var rhinoScene: PackedScene

var total = 0

func _timeout() -> void:
	if total < 20:
		var rhino = rhinoScene.instantiate()
		
		rhino.global_position = Vector2(randi_range(0, 4096), -16384)
		var size = randf_range(1.5, 2.5)
		rhino.scale = Vector2(size, size)
		add_child(rhino)
		total += 1
