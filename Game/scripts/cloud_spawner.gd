extends Node2D

@onready var nut: Node2D = $"../Nut"

@export var cloudScene: PackedScene
@export var startAlt = 1024
@export var stopAlt = 16384

var startY: float

func _ready() -> void:
	startY = nut.global_position.y

func _timeout() -> void:
	var alt = startY - nut.global_position.y
	
	if alt >= stopAlt:
		return
	
	if alt >= startAlt:
		spawn_cloud()

func spawn_cloud():
	var camera = get_viewport().get_camera_2d()
	var view = get_viewport_rect().size / camera.zoom
	var center = camera.get_screen_center_position()
	var cloud = cloudScene.instantiate()
	
	cloud.speed = randf_range(30, 70)
	
	var cloudScale = randf_range(0.7, 1.3)
	cloud.scale = Vector2(cloudScale, cloudScale)
	
	var y = randf_range(center.y - view.y * 0.5, center.y + view.y * 0.5)
	
	var x = center.x - view.x * 0.5 - 100
	cloud.position = Vector2(x, y) - global_position
	
	add_child(cloud)
