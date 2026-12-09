extends Node2D

@onready var nut = $"../Nut"

@export var rhinoScene: PackedScene

var total = 0

func _timeout() -> void:
	if nut.fuelCollected < 2050:
		nut.rhinoLevel = 1
		if total < 20:
			spawn()
	elif nut.fuelCollected < 10050:
		nut.rhinoLevel = 2
		if total < 50:
			spawn(2)
	elif nut.fuelCollected < 20050:
		nut.rhinoLevel = 3
		if total < 100:
			spawn(3)
	else:
		nut.rhinoLevel = 4
		if total < 200:
			spawn(4)

func spawn(level = 1):
	var rhino = rhinoScene.instantiate()
	
	rhino.level = level
	rhino.global_position = Vector2(randi_range(0, 4096), -16384)
	var size = randf_range(1.5, 3) + level / 2.0
	rhino.scale = Vector2(size, size)
	rhino.modulate = Color(1 + level / 4.0, 1, 1 + level / 4.0)
	add_child(rhino)
	total += 1
