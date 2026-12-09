extends Panel

@onready var nut = $"../../Nut"
@onready var grid = $PanelContainer/VBoxContainer/GridContainer

var items = {
	"Fuel1": {"cost": 500, "single": true},
	"Fuel2": {"cost": 2000, "requires": "Fuel1", "single": true},
	"Fuel3": {"cost": 5000, "requires": "Fuel2", "single": true},
	"Bullet1": {"cost": 100, "single": false},
	"Bullet2": {"cost": 1000, "single": true},
	"Bullet3": {"cost": 5000, "single": true},
	"Vehicle1": {"cost": 2500, "single": true},
	"Vehicle2": {"cost": 5000, "requires": "Vehicle1", "single": true},
	"Vehicle3": {"cost": 25000, "requires": "Vehicle2", "single": true},
}
var purchased = {}

func _ready() -> void:
	for button in grid.get_children():
		button.pressed.connect(_on_purchase.bind(button))
		button.focus_mode = Control.FOCUS_NONE
	visibility_changed.connect(refresh)
	refresh()
		
func _on_purchase(button):
	var id = button.name
	var item = items[id]
	if nut.fuel > item.cost:
		nut.fuel -= item.cost
		if item.single:
			purchased[id] = true
		
		match id:
			"Fuel1": nut.collectionEfficiency = 1.5
			"Fuel2": nut.collectionEfficiency = 2
			"Fuel3": nut.collectionEfficiency = 3
			"Bullet1": nut.ammo += 10
			"Bullet2": nut.piercing = true
			"Bullet3": nut.multishot = true
			"Vehicle1": nut.plane = 2; nut.sprite.sprite_frames = nut.airliner; nut.baseZoom = 1.75
			"Vehicle2": nut.plane = 3; nut.sprite.sprite_frames = nut.jet; nut.baseZoom = 1.5
			"Vehicle3": nut.plane = 4; nut.sprite.sprite_frames = nut.rocket; nut.baseZoom = 1.25; nut.sprite.play("default"); nut.rotation = 0; nut.sprite.flip_h = false
		
		refresh()

func refresh():
	for button in grid.get_children():
		var id = button.name
		var item = items[id]
		if purchased.has(id) or item.has("requires") and not purchased.has(item.requires) or nut.fuel <= item.cost:
			button.disabled = true
		else:
			button.disabled = false
