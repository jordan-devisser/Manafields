extends Node2D

var face_value : int = -1

@onready var sprite = get_node("Sprite2D")

const TEXTURES_NORMAL = [
	null,
	"res://art/dice_roller/dice_normal/dice face 1.png",
	"res://art/dice_roller/dice_normal/dice face 2.png",
	"res://art/dice_roller/dice_normal/dice face 3.png",
	"res://art/dice_roller/dice_normal/dice face 4.png",
	"res://art/dice_roller/dice_normal/dice face 5.png",
	"res://art/dice_roller/dice_normal/dice face 6.png"
]

const TEXTURES_RED = [
	null,
	"res://art/dice_roller/dice_red/dice red face 1.png",
	"res://art/dice_roller/dice_red/dice red face 2.png",
	"res://art/dice_roller/dice_red/dice red face 3.png",
	"res://art/dice_roller/dice_red/dice red face 4.png",
	"res://art/dice_roller/dice_red/dice red face 5.png",
	"res://art/dice_roller/dice_red/dice red face 6.png"
]

func set_face_value(value : int, is_fail : bool):
	if value > 0 && value < 7:
		self.face_value = value
		if is_fail:
			sprite.texture = TEXTURES_RED[value]
		else:
			sprite.texture = TEXTURES_NORMAL[value]
