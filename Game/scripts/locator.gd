extends Sprite2D

@onready var nut = $"../../Nut"

var worldWidth = 4096

func _physics_process(_delta: float) -> void:
	var closestVector
	var closestDistance = INF

	for current in get_tree().get_nodes_in_group("rhinos"):
		var rhino = current as Node2D
		if rhino == null:
			continue

		var rhinoDistance = rhino.global_position - nut.global_position

		if rhinoDistance.x > worldWidth / 2.0:
			rhinoDistance.x -= worldWidth
		elif rhinoDistance.x < -worldWidth / 2.0:
			rhinoDistance.x += worldWidth

		var distance = rhinoDistance.length_squared()
		if distance < closestDistance:
			closestDistance = distance
			closestVector = rhinoDistance

	if closestDistance == INF:
		visible = false
		return

	visible = true
	global_rotation = closestVector.angle() + PI / 2.0
