extends Panel

@onready var guide = $Guide
@onready var death = $Death
@onready var nut = $"../../Nut"

func _ready() -> void:
	get_tree().paused = true

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel") and not nut.won and not death.visible:
		get_tree().paused = not get_tree().paused
		visible = not visible
		guide.hide()
	if Input.is_action_just_pressed("restart") and visible:
		_on_restart_pressed()

func _on_resume_pressed() -> void:
	get_tree().paused = false
	visible = false

func _on_guide_pressed() -> void:
	guide.show()

func _on_continue_pressed() -> void:
	guide.hide()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
