extends Control

@onready var warmaster_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Warmaster_Button")
@onready var wizard_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Wizard_Button")
@onready var drummer_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Drummer_Button")
@onready var cleric_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Cleric_Button")

@onready var infantry_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_Button")
@onready var cavalry_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_Button")
@onready var archers_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_Button")

@onready var TEXTURES = {
	"humans": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/humans/human_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/humans/human_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/humans/human_cleric_no_anim.png")
	},
	"elves": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/elves/elf_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/elves/elf_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cleric_no_anim.png")
	},
	"orcs": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cleric_no_anim.png")
	},
	"undead": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/undead/undead_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/undead/undead_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cleric_no_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/no_anims/undead/undead_zombie_no_anim.png")
	}	
}

var faction = null

func refresh_list(faction : String, allow_type : String):
	if allow_type not in ["heroes", "troops"]:
		assert(false, "ERROR - Attempted to build unit selection list with invalid unit category!")
		return
	elif faction not in ["humans", "elves", "orcs", "undead"]:
		assert(false, "ERROR - Attempted to build unit selection list with an invalid faction type!")
		return
	
	self.faction = faction
	
	var allow_heroes = false
	var allow_troops = false
	if allow_type == "heroes":
		allow_heroes = true
		allow_troops = false
	else:
		allow_heroes = false
		allow_troops = true
	
	warmaster_button.icon = TEXTURES[self.faction]["warmaster"]
	warmaster_button.get_node("Add_Warmaster_Button").visible = allow_heroes
	
	wizard_button.icon = TEXTURES[self.faction]["wizard"]
	wizard_button.get_node("Add_Wizard_Button").visible = allow_heroes
	
	drummer_button.icon = TEXTURES[self.faction]["drummer"]
	drummer_button.get_node("Add_Drummer_Button").visible = allow_heroes
	
	cleric_button.icon = TEXTURES[self.faction]["cleric"]
	cleric_button.get_node("Add_Cleric_Button").visible = allow_heroes
	
	infantry_button.icon = TEXTURES[self.faction]["infantry"]
	infantry_button.get_node("Add_Infantry_Button").visible = allow_troops
	
	cavalry_button.icon = TEXTURES[self.faction]["cavalry"]
	cavalry_button.get_node("Add_Cavalry_Button").visible = allow_troops
	
	archers_button.icon = TEXTURES[self.faction]["archers"]
	archers_button.get_node("Add_Archers_Button").visible = allow_troops
	
	
