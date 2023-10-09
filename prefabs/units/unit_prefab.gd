extends CharacterBody2D

@onready var TEXTURES = {
	'infantry': preload("res://art/placeholder/spr_infantry.png"),
	'cavalry': preload("res://art/placeholder/sprite_cavalry.png"),
	'archers': preload("res://art/placeholder/sprite_archers.png"),
	'warmaster': preload("res://art/placeholder/sprite_warmaster.png"),
	'wizard': preload("res://art/placeholder/sprite_wizard.png"),
	'drummer': preload("res://art/placeholder/sprite_drummer.png"),
	'cleric': preload("res://art/placeholder/sprite_cleric.png")
}

@onready var sprite = get_node("Sprite2D")

# UNIT STATE - For updating it's own visual indicators (health bars, buff icons, etc)
var unit_name : String
var is_general : bool
var buff_to_hit : bool
var buff_to_break : bool
var buff_to_armour : bool
var hp_lost : int

func set_sprite(unit_name : String):
	if TEXTURES.has(unit_name):
		sprite.texture = TEXTURES[unit_name]
	else:
		assert(false, "ERROR: Invalid unit name given when attempting to load sprite texture")

func init_unit(unit_name : String, is_general : bool, buff_to_hit : bool, buff_to_break : bool, buff_to_armour : bool, hp_lost : int):
	set_sprite(unit_name)
	self.unit_name = unit_name
	self.is_general = is_general
	self.buff_to_hit = buff_to_hit
	self.buff_to_break = buff_to_break
	self.buff_to_armour = buff_to_armour
	self.hp_lost = hp_lost
	
