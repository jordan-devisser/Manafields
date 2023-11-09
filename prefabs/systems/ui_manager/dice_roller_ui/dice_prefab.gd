extends Node2D

var face_value : int = -1
var snap_position : Vector2

var is_fail : bool = false

@onready var sprite = get_node("Sprite2D")
var dice_roller_ui = null

signal clicked(dice_prefab : Node2D)

const TEXTURES_NORMAL = [
	null,
	preload("res://art/dice_roller/dice_normal/dice face 1.png"),
	preload("res://art/dice_roller/dice_normal/dice face 2.png"),
	preload("res://art/dice_roller/dice_normal/dice face 3.png"),
	preload("res://art/dice_roller/dice_normal/dice face 4.png"),
	preload("res://art/dice_roller/dice_normal/dice face 5.png"),
	preload("res://art/dice_roller/dice_normal/dice face 6.png")
]

const TEXTURES_RED = [
	null,
	preload("res://art/dice_roller/dice_red/dice red face 1.png"),
	preload("res://art/dice_roller/dice_red/dice red face 2.png"),
	preload("res://art/dice_roller/dice_red/dice red face 3.png"),
	preload("res://art/dice_roller/dice_red/dice red face 4.png"),
	preload("res://art/dice_roller/dice_red/dice red face 5.png"),
	preload("res://art/dice_roller/dice_red/dice red face 6.png")
]

func set_face_value(value : int, is_fail : bool):
	if value > 0 && value < 7:
		self.face_value = value
		if is_fail:
			self.is_fail = true
			sprite.texture = TEXTURES_RED[value]
		else:
			sprite.texture = TEXTURES_NORMAL[value]

func set_snap_position(snap_position : Vector2):
	self.snap_position = snap_position
	self.position = self.snap_position

func inject_dice_roller_ui(dice_roller_ui : Node2D):
	self.dice_roller_ui = dice_roller_ui
	self.connect("clicked", Callable(dice_roller_ui, "_on_failure_dice_click"))

func _on_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if self.is_fail && dice_roller_ui != null:
			clicked.emit(self)
