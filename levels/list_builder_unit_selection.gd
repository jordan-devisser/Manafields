extends Control

@onready var warmaster_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Warmaster_Button")
@onready var wizard_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Wizard_Button")
@onready var drummer_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Drummer_Button")
@onready var cleric_button = get_node("Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container/Cleric_Button")

@onready var infantry_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_1_Button
@onready var infantry_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_2_Button
@onready var infantry_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Infantry_3_Button

@onready var cavalry_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_1_Button
@onready var cavalry_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_2_Button
@onready var cavalry_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Cavalry_3_Button

@onready var archers_1_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_1_Button
@onready var archers_2_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_2_Button
@onready var archers_3_button = $Unit_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container/Archers_3_Button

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
	
	warmaster_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["warmaster"]
	warmaster_button.get_node("Add_Warmaster_Button").visible = allow_heroes
	
	wizard_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["wizard"]
	wizard_button.get_node("Add_Wizard_Button").visible = allow_heroes
	
	drummer_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["drummer"]
	drummer_button.get_node("Add_Drummer_Button").visible = allow_heroes
	
	cleric_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cleric"]
	cleric_button.get_node("Add_Cleric_Button").visible = allow_heroes
	
	infantry_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level1"]
	infantry_1_button.get_node("Add_Infantry_1_Button").visible = allow_troops

	infantry_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level2"]
	infantry_2_button.get_node("Add_Infantry_2_Button").visible = allow_troops
	
	infantry_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["infantry_level3"]
	infantry_3_button.get_node("Add_Infantry_3_Button").visible = allow_troops
	
	cavalry_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level1"]
	cavalry_1_button.get_node("Add_Cavalry_1_Button").visible = allow_troops
	
	cavalry_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level2"]
	cavalry_2_button.get_node("Add_Cavalry_2_Button").visible = allow_troops
	
	cavalry_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["cavalry_level3"]
	cavalry_3_button.get_node("Add_Cavalry_3_Button").visible = allow_troops
	
	archers_1_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level1"]
	archers_1_button.get_node("Add_Archers_1_Button").visible = allow_troops
	
	archers_2_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level2"]
	archers_2_button.get_node("Add_Archers_2_Button").visible = allow_troops
	
	archers_3_button.icon = GlobalTextures.STATIC_TEXTURES[self.faction]["archers_level3"]
	archers_3_button.get_node("Add_Archers_3_Button").visible = allow_troops
	
	
