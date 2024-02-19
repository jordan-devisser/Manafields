extends CharacterBody2D

@onready var TEXTURES = {
	"humans": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/humans/human_infantry_idle.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/humans/human_cavalry_idle.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/humans/human_archers_idle.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/humans/human_warmaster_idle.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/humans/human_wizard_idle.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/humans/human_drummer_idle.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/humans/human_cleric_idle.png")
	},
	"elves": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cleric_idle_anim.png")
	},
	"orcs": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cleric_idle_anim.png")
	},
	"undead": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cleric_idle_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_zombie_idle_anim.png")
	}	
}

@onready var hp_status_label = get_node("HP_Status_Label")
@onready var armour_buff = get_node("Armour_Buff")
@onready var general_icon = get_node("General_Icon")

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")
@onready var event_bus = get_tree().get_root().get_node("Main").get_node("Event_Bus")

@onready var sprite = get_node("Sprite2D")
@onready var animation_player = get_node("AnimationPlayer")

@onready var fought_icon = $Fought_Icon
@onready var shot_icon = $Shot_Icon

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
		if client_manager.ok_to_drag(unit_data):
			global_position = get_global_mouse_position()
			grid_manager.snap_node_to_grid(self)
			is_being_dragged = true
	
	if is_being_dragged && Input.is_action_just_released("click"):
		is_being_dragged = false
		position = snap_pos
		client_manager.dragged_unit_dropped(unit_data, grid_manager.grid_xy_from_mouse())

func set_animation_player(animate : bool):
	if animate:
		animation_player.play()
	else:
		animation_player.stop(true)

func set_sprite(faction : String, unit_name : String):
	if TEXTURES.has(faction):
		if TEXTURES[faction].has(unit_name):
			sprite.texture = TEXTURES[faction][unit_name]
		else:
			assert(false, "ERROR: Invalid unit name given when attempting to load sprite texture from faction " + faction)
	else:
		assert(false, "ERROR: Invalid faction given when attempting to load sprite texture")

func init_unit(unit_data : Unit):
	set_sprite(unit_data.faction, unit_data.unit_name)
	self.unit_data = unit_data
	
	self.unit_name = unit_data.unit_name
	if unit_data is Hero_Unit:
		self.is_general = unit_data.is_general
		general_icon.visible = unit_data.is_general
	else:
		self.is_general = false
	self.buff_to_hit = false
	self.buff_to_break = false
	self.buff_to_armour = false
	self.hp_lost = unit_data.hp_lost
	
	check_for_humans_buff()
	
	update_hp_label()

func update_hp_label():
	# Do not apply HP label for full health units
	if hp_lost == 0:
		return
		
	var remaining = unit_data.hp_total - hp_lost
	hp_status_label.text = str(remaining)

func check_for_humans_buff():
	if unit_data.faction != "humans":
		return
	
	if client_manager.match_state.game_summary.size() > 0:
		for order in client_manager.match_state.game_summary[-1].orders:
			if order is Humans_Order:
				if order.player_index == unit_data.player_index:
					set_armour_buff(true)
		
	if client_manager.match_state.game_summary.size() > 1:
		for order in client_manager.match_state.game_summary[-2].orders:
			if order is Humans_Order:
				if order.player_index == unit_data.player_index:
					set_armour_buff(true)

func set_armour_buff(show : bool):
	if show:
		armour_buff.visible = true
	else:
		armour_buff.visible = false

func set_shot_icon(show : bool):
	if show:
		shot_icon.visible = true
	else:
		shot_icon.visible = false

func set_fought_icon(show : bool):
	if show:
		fought_icon.visible = true
	else:
		fought_icon.visible = false

func _on_input_event(viewport, event, shape_idx):
	if Input.is_action_just_pressed("click"):
		event_bus.flag_unit_clicked(unit_data, global_position)
	


