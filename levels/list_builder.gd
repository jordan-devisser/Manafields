extends CanvasLayer

var gold_button_stylebox = load("res://prefabs/ui_prefabs/nine_patch_buttons/gold_nine_patch_button.tres")
var grey_button_stylebox = load("res://prefabs/ui_prefabs/nine_patch_buttons/default_nine_patch_button.tres")

@onready var humans_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/Faction_Select_Container/Humans_Button")
@onready var elves_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/Faction_Select_Container/Elves_Button")
@onready var orcs_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/Faction_Select_Container/Orcs_Button")
@onready var undead_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/Faction_Select_Container/Undead_Button")

@onready var list_name_field = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/List_Name_Container/List_Name_LineEdit")

@onready var save_list_button = get_node("List_Builder/Save_Button")

var faction = "humans"
var list_name = null

var general = null
var heroes = []
var troops = []

var total_points = 0

func _ready():
	# Default to Humans in list builder
	_on_humans_button_pressed()

func rebuild_units_in_list():
	pass

func refresh_save_button():
	# Show Save Button if:
		# list_name value != ""
		# general != null
		# troops contains 4+ Infantry
		# total_points <= 300
	
	# If validated, show Save Button:
	# save_list_button.disabled = false
	# save_list_button.modulate.a = 1
	
	# Else, hide Save Button:
	# save_list_button.disabled = true
	# save_list_button.modulate.a = 0.6
	pass

func _on_humans_button_pressed():
	self.faction = "humans"

	humans_button.add_theme_stylebox_override("normal", gold_button_stylebox)
	humans_button.add_theme_stylebox_override("pressed", gold_button_stylebox)
	
	elves_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	elves_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	orcs_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	orcs_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	undead_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	undead_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	rebuild_units_in_list()

func _on_elves_button_pressed():
	self.faction = "elves"
	
	humans_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	humans_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	elves_button.add_theme_stylebox_override("normal", gold_button_stylebox)
	elves_button.add_theme_stylebox_override("pressed", gold_button_stylebox)
	
	orcs_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	orcs_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	undead_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	undead_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	rebuild_units_in_list()

func _on_orcs_button_pressed():
	self.faction = "orcs"
	
	humans_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	humans_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	elves_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	elves_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	orcs_button.add_theme_stylebox_override("normal", gold_button_stylebox)
	orcs_button.add_theme_stylebox_override("pressed", gold_button_stylebox)
	
	undead_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	undead_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	rebuild_units_in_list()

func _on_undead_button_pressed():
	self.faction = "undead"
	
	humans_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	humans_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	elves_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	elves_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	orcs_button.add_theme_stylebox_override("normal", grey_button_stylebox)
	orcs_button.add_theme_stylebox_override("pressed", grey_button_stylebox)
	
	undead_button.add_theme_stylebox_override("normal", gold_button_stylebox)
	undead_button.add_theme_stylebox_override("pressed", gold_button_stylebox)
	
	rebuild_units_in_list()

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_list_name_line_edit_text_changed(new_text):
	# Do not allow empty strings
	if len(new_text) < 1:
		list_name = ""
		refresh_save_button()
		return
	
	if new_text.to_lower()[0] not in ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z"]:
		list_name = ""
		refresh_save_button()
		return
	
	list_name = new_text
	refresh_save_button()
