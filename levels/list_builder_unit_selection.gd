extends Control

@onready var manager = $".."

@onready var warmaster_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Warmaster_Button")
@onready var warmaster_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Warmaster_Button/Warmaster_Label

@onready var wizard_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Wizard_Button")
@onready var wizard_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Wizard_Button/Wizard_Label

@onready var drummer_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Drummer_Button")
@onready var drummer_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Drummer_Button/Drummer_Label

@onready var cleric_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Cleric_Button")
@onready var cleric_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Cleric_Button/Cleric_Label


@onready var infantry_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_1_Button
@onready var infantry_1_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_1_Button/Infantry_1_Label
@onready var infantry_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_2_Button
@onready var infantry_2_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_2_Button/Infantry_2_Label
@onready var infantry_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_3_Button
@onready var infantry_3_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_3_Button/Infantry_3_Label

@onready var cavalry_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_1_Button
@onready var cavalry_1_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_1_Button/Cavalry_1_Label
@onready var cavalry_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_2_Button
@onready var cavalry_2_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_2_Button/Cavalry_2_Label
@onready var cavalry_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_3_Button
@onready var cavalry_3_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_3_Button/Cavalry_3_Label

@onready var archers_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_1_Button
@onready var archers_1_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_1_Button/Archers_1_Label
@onready var archers_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_2_Button
@onready var archers_2_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_2_Button/Archers_2_Label
@onready var archers_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_3_Button
@onready var archers_3_label = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_3_Button/Archers_3_Label

var faction = null

func _ready():
	refresh_list(manager.faction, "heroes")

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
	
	warmaster_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["warmaster"]
	update_label("warmaster")
	warmaster_button.get_node("Add_Warmaster_Button").visible = allow_heroes
	
	wizard_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["wizard"]
	update_label("wizard")
	wizard_button.get_node("Add_Wizard_Button").visible = allow_heroes
	
	drummer_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["drummer"]
	update_label("drummer")
	drummer_button.get_node("Add_Drummer_Button").visible = allow_heroes
	
	cleric_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cleric"]
	update_label("cleric")
	cleric_button.get_node("Add_Cleric_Button").visible = allow_heroes
	
	infantry_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level1"]
	update_label("infantry_level1")
	infantry_1_button.get_node("Add_Infantry_1_Button").visible = allow_troops

	infantry_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level2"]
	update_label("infantry_level2")
	infantry_2_button.get_node("Add_Infantry_2_Button").visible = allow_troops
	
	infantry_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level3"]
	update_label("infantry_level3")
	infantry_3_button.get_node("Add_Infantry_3_Button").visible = allow_troops
	
	cavalry_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level1"]
	update_label("cavalry_level1")
	cavalry_1_button.get_node("Add_Cavalry_1_Button").visible = allow_troops
	
	cavalry_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level2"]
	update_label("cavalry_level2")
	cavalry_2_button.get_node("Add_Cavalry_2_Button").visible = allow_troops
	
	cavalry_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level3"]
	update_label("cavalry_level3")
	cavalry_3_button.get_node("Add_Cavalry_3_Button").visible = allow_troops
	
	archers_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level1"]
	update_label("archers_level1")
	archers_1_button.get_node("Add_Archers_1_Button").visible = allow_troops
	
	archers_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level2"]
	update_label("archers_level2")
	archers_2_button.get_node("Add_Archers_2_Button").visible = allow_troops
	
	archers_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level3"]
	update_label("archers_level3")
	archers_3_button.get_node("Add_Archers_3_Button").visible = allow_troops
	
func update_label(unit_name : String):
	var unit = manager.get_unit_data_from_name(unit_name)
	var label
	
	match unit_name:
		"warmaster":
			label = warmaster_label
		"wizard":
			label = wizard_label
		"drummer":
			label = drummer_label
		"cleric":
			label = cleric_label
		
		"infantry_level1":
			label = infantry_1_label
		"infantry_level2":
			label = infantry_2_label
		"infantry_level3":
			label = infantry_3_label
		"cavalry_level1":
			label = cavalry_1_label
		"cavalry_level2":
			label = cavalry_2_label
		"cavalry_level3":
			label = cavalry_3_label
		"archers_level1":
			label = archers_1_label
		"archers_level2":
			label = archers_2_label
		"archers_level3":
			label = archers_3_label
	
	label.text = unit.pretty_name + " (" + str(unit.points_cost) + ")"
	
	# Dispose of unit once created
	unit.queue_free()
