extends TileMapLayer

var worldWidth = 4096

func _ready() -> void:
	if position.x != 0:
		return
	for offset in [-worldWidth, worldWidth]:
		var copy = duplicate()
		copy.position.x = offset
		add_sibling.call_deferred(copy)
