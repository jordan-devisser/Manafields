extends CharacterBody2D

@onready var TEXTURES = {
	'infantry': preload("res://art/comissioned_placeholder/idle_anims/infantry_idle.png"),
	'cavalry': preload("res://art/comissioned_placeholder/idle_anims/cavalry_idle.png"),
	'archers': preload("res://art/comissioned_placeholder/idle_anims/archers_idle.png"),
	'warmaster': preload("res://art/comissioned_placeholder/idle_anims/warmaster_idle.png"),
	'wizard': preload("res://art/comissioned_placeholder/idle_anims/wizard_idle.png"),
	'drummer': preload("res://art/comissioned_placeholder/idle_anims/drummer_idle.png"),
	'cleric': preload("res://art/comissioned_placeholder/idle_anims/cleric_idle.png"),
	'zombie': preload("res://art/comissioned_placeholder/idle_anims/zombie_idle_PLACEHOLDER.png")
}

@onready var hp_status_label = get_node("HP_Status_Label")

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")
@onready var event_bus = get_tree().get_root().get_node("Main").get_node("Event_Bus")
@onready var sprite = get_node("Sprite2D")

var unit_data : Unit

var snap_pos : Vector2 = Vector2(-1, 0) # default value
var is_being_dragged : bool = false

# UNIT STATE - For updating it's own visual indicators (health bars, buff icons, etc)
var unit_name : String
var is_general : bool
var buff_to_hit : bool
var buff_to_break : bool
var buff_to_armour : bool
var hp_lost : int

func _process(delta):
	if Input.is_action_pressed("click"):
		if client_manager.ok_to_drag(unit_data): # && client_manager.selected_unit == unit_data:
			position = get_global_mouse_position()
			grid_manager.snap_node_to_grid(self)
			is_being_dragged = true
	
	if is_being_dragged && Input.is_action_just_released("click"):
		is_being_dragged = false
		position = snap_pos
		#position = grid_manager.grid_xy_from_mouse() # temporarily drop unit at target, wait for confirmation
		client_manager.dragged_unit_dropped(unit_data, grid_manager.grid_xy_from_mouse())

func set_sprite(unit_name : String):
	if TEXTURES.has(unit_name):
		sprite.texture = TEXTURES[unit_name]
	else:
		assert(false, "ERROR: Invalid unit name given when attempting to load sprite texture")

func init_unit(unit_data : Unit):
	set_sprite(unit_data.unit_name)
	self.unit_data = unit_data
	
	self.unit_name = unit_data.unit_name
	if unit_data is Hero_Unit:
		self.is_general = unit_data.is_general
	else:
		self.is_general = false
	self.buff_to_hit = false
	self.buff_to_break = false
	self.buff_to_armour = false
	self.hp_lost = unit_data.hp_lost
	
	update_hp_label()

func update_hp_label():
	# Do not apply HP label for full health units
	if hp_lost == 0:
		return
		
	var remaining = unit_data.hp_total - hp_lost
	hp_status_label.text = str(remaining)

func _on_input_event(viewport, event, shape_idx):
	if Input.is_action_just_pressed("click"):
		event_bus.flag_unit_clicked(unit_data, global_position)
		return
