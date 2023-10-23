extends CharacterBody2D

@onready var TEXTURES = {
	'infantry': preload("res://art/comissioned_placeholder/infantry_no_anim.png"),
	'cavalry': preload("res://art/comissioned_placeholder/cavalry_no_anim.png"),
	'archers': preload("res://art/comissioned_placeholder/archer_no_anim.png"),
	'warmaster': preload("res://art/comissioned_placeholder/warmaster_no_anim.png"),
	'wizard': preload("res://art/comissioned_placeholder/wizard_no_anim.png"),
	'drummer': preload("res://art/comissioned_placeholder/drummer_no_anim.png"),
	'cleric': preload("res://art/comissioned_placeholder/cleric_no_anim.png")
}

@onready var event_bus = get_tree().get_root().get_node("Main").get_node("Event_Bus")
@onready var sprite = get_node("Sprite2D")

var unit_data : Unit

# UNIT STATE - For updating it's own visual indicators (health bars, buff icons, etc)
var unit_name : String
var is_general : bool
var buff_to_hit : bool
var buff_to_break : bool
var buff_to_armour : bool
var hp_lost : int

func _ready():
	input_pickable = true

func set_sprite(unit_name : String):
	if TEXTURES.has(unit_name):
		sprite.texture = TEXTURES[unit_name]
	else:
		assert(false, "ERROR: Invalid unit name given when attempting to load sprite texture")

func init_unit(unit_data : Unit, unit_name : String, is_general : bool, buff_to_hit : bool, buff_to_break : bool, buff_to_armour : bool, hp_lost : int):
	set_sprite(unit_name)
	self.unit_data = unit_data
	
	self.unit_name = unit_name
	self.is_general = is_general
	self.buff_to_hit = buff_to_hit
	self.buff_to_break = buff_to_break
	self.buff_to_armour = buff_to_armour
	self.hp_lost = hp_lost


func _on_input_event(viewport, event, shape_idx):
	if Input.is_action_just_pressed("click"):
		event_bus.flag_unit_clicked(unit_data, global_position)
