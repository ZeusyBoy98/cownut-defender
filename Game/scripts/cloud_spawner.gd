extends Node2D

@onready var plane: Node2D = $"../Nut"

@export var cloudScene: PackedScene
@export var startAlt = 1024
@export var stopAlt = 16384

var startY: float

func _ready() -> void:
	startY = plane.global_position.y

func _timeout() -> void:
	var alt = startY - plane.global_position.y
	
	if alt >= stopAlt:
		$Timer.stop()
		return
	
	if alt >= startAlt:
		spawn_cloud()

func spawn_cloud():
	var camera = get_viewport().get_camera_2d()
	var visible = get_viewport_rect().size / camera.zoom
	var center = camera.get_screen_center_position()
	var cloud = cloudScene.instantiate()
	
	cloud.speed = randf_range(30, 70)
	
	var cloudScale = randf_range(0.7, 1.3)
	cloud.scale = Vector2(cloudScale, cloudScale)
	
	var y = randf_range(center.y - visible.y * 0.5, center.y + visible.y * 0.5)
	
	add_child(cloud)
	
	var x = center.x - visible.x * 0.5 - 100
	cloud.global_position = Vector2(x, y)
