extends CanvasLayer

var gold_button_stylebox = load("res://prefabs/ui_prefabs/nine_patch_buttons/gold_nine_patch_button.tres")
var grey_button_stylebox = load("res://prefabs/ui_prefabs/nine_patch_buttons/default_nine_patch_button.tres")

@onready var item_list_prefab = preload("res://prefabs/ui_prefabs/army_list_item_container.tscn")

@onready var list_builder = get_node("List_Builder")
@onready var unit_selection = get_node("Unit_Selection")
@onready var unit_stats_panel = unit_selection.get_node("Unit_Stats_Panel")

@onready var scroll_container = list_builder.get_node("Army_List_Panel/MarginContainer/ScrollContainer")
@onready var general_container = list_builder.get_node("Army_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/General_Container")
@onready var heroes_container = list_builder.get_node("Army_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Heroes_Container")
@onready var troops_container = list_builder.get_node("Army_List_Panel/MarginContainer/ScrollContainer/VBoxContainer/Troops_Container")

@onready var humans_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/VBoxContainer2/Faction_Select_Container/Humans_Button")
@onready var elves_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/VBoxContainer2/Faction_Select_Container/Elves_Button")
@onready var orcs_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/VBoxContainer2/Faction_Select_Container/Orcs_Button")
@onready var undead_button : Button = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/VBoxContainer2/Faction_Select_Container/Undead_Button")

@onready var faction_drop_down = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/VBoxContainer2/Faction_Select_Dropdown")
@onready var faction_notes_label = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/Faction_Notes_Label")
@onready var list_name_field = get_node("List_Builder/List_Settings_Panel/MarginContainer/VBoxContainer/List_Name_Container/List_Name_LineEdit")

@onready var general_rule_label = general_container.get_node("HBoxContainer/Rule_Label")
@onready var heroes_rule_label = heroes_container.get_node("HBoxContainer/Rule_Label")
@onready var troops_rule_label = troops_container.get_node("HBoxContainer/Rule_Label")

@onready var points_label : Label = get_node("Points_Label")
@onready var save_list_button = get_node("List_Builder/Save_Button")

var faction = "humans"
var list_name = null

var general = null
var heroes = []
var troops = []

var total_points = 0

var current_category = null

func _ready():
	# If a list has been selected for editing in MenuGlobals autoload, load that up instead
	if MenuGlobals.editable_list_contents != null:
		var list = MenuGlobals.editable_list_contents
		resume_list(list["faction"], MenuGlobals.editable_list_path, list["general"], list["heroes"], list["troops"])
		
		# Reset globals
		MenuGlobals.editable_list_contents = null
		MenuGlobals.editable_list_path = null
	# Otherwise, default to Humans in list builder
	else:
		_on_humans_button_pressed()
		
func _process(delta):
	# This is needed because LineEdit signals are not working on android with the Virtual Keyboard
	var new_text = list_name_field.text
	if new_text != list_name:
		validate_and_set_list_name(new_text)

func resume_list(faction : String, list_path : String, general : String, heroes : Array, troops : Array):
	self.faction = faction
	match faction:
		"humans":
			faction_drop_down.select(0)
			_on_humans_button_pressed()
		"elves":
			faction_drop_down.select(1)
			_on_elves_button_pressed()
		"orcs":
			faction_drop_down.select(2)
			_on_orcs_button_pressed()
		"undead":
			faction_drop_down.select(3)
			_on_undead_button_pressed()
	
	current_category = "general"
	add_hero_unit(general)
	
	current_category = "heroes"
	for hero in heroes:
		add_hero_unit(hero)

	current_category = "troops"
	for troop in troops:
		add_troop_unit(troop)
	
	list_name = list_path.replace(".json", "")
	list_name_field.text = list_path.replace(".json", "")
	
	current_category = null
	rebuild_units_in_list()

func rebuild_units_in_list():
	# 0) Hide rules warnings
	hide_rule_warnings()
	
	# 1) For each of the three categories, loop over and queue free nodes inside (skip first node, this is the category label)
	for node in general_container.get_node("List_Items").get_children():
		node.queue_free()
	
	for node in heroes_container.get_node("List_Items").get_children():
		node.queue_free()
	
	for node in troops_container.get_node("List_Items").get_children():
		node.queue_free()
	
	# 2) BUILD A SINGLE BUTTON FOR THE GENERAL
	if general != null:
		var container = general_container.get_node("List_Items")
		var unit_data = get_unit_data_from_name(general)
		var list_item = item_list_prefab.instantiate()
		
		container.add_child(list_item)
		list_item.select_unit(unit_data)
		
		# Listen for clicks on this item's delete button
		list_item.connect("delete_button_pressed", Callable(self, "clear_unit").bind("general", unit_data.unit_name))
	else:
		var container = general_container.get_node("List_Items")
		var list_item = item_list_prefab.instantiate()
		
		container.add_child(list_item)
		list_item.connect("add_button_pressed", Callable(self, "show_unit_selection").bind("general", "heroes"))
	
	# 3) BUILD 1 - 2 BUTTONS FOR HERO SLOTS
	var _heroes_container = heroes_container.get_node("List_Items")
	for hero in self.heroes:
		var unit_data = get_unit_data_from_name(hero)
		var list_item = item_list_prefab.instantiate()
		
		_heroes_container.add_child(list_item)
		list_item.select_unit(unit_data)
		
		list_item.connect("delete_button_pressed", Callable(self, "clear_unit").bind("heroes", hero))
	
	if self.heroes.size() <= 1:
		var list_item = item_list_prefab.instantiate()
		
		_heroes_container.add_child(list_item)
		list_item.connect("add_button_pressed", Callable(self, "show_unit_selection").bind("heroes", "heroes"))

	# 4) BUILD 1 - N BUTTONS FOR TROOPS SLOTS
	var _troops_container = troops_container.get_node("List_Items")
	for troop in self.troops:
		var unit_data = get_unit_data_from_name(troop)
		var list_item = item_list_prefab.instantiate()
		
		_troops_container.add_child(list_item)
		list_item.select_unit(unit_data)
		
		list_item.connect("delete_button_pressed", Callable(self, "clear_unit").bind("troops", troop))
	
	var extra_list_item = item_list_prefab.instantiate()
	_troops_container.add_child(extra_list_item)
	extra_list_item.connect("add_button_pressed", Callable(self, "show_unit_selection").bind("troops", "troops"))
	
	# With list updated, update points label and then check conditions for complete list
	points_label.text = "POINTS:\n" + str(total_points) + " / 300"
	if total_points > 300:
		points_label.add_theme_color_override("font_color", Color.RED)
	else:
		points_label.add_theme_color_override("font_color", Color.WHITE)
	refresh_save_button()

func get_unit_data_from_name(unit_name : String):
	match unit_name:
		"warmaster":
			return Warmaster_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"wizard":
			return Wizard_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"cleric":
			return Cleric_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"drummer":
			return Drummer_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
			
		"infantry_level1":
			return Infantry_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"infantry_level2":
			return Infantry_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"infantry_level3":
			return Infantry_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		
		"cavalry_level1":
			return Cavalry_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"cavalry_level2":
			return Cavalry_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"cavalry_level3":
			return Cavalry_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		
		"archers_level1":
			return Archers_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"archers_level2":
			return Archers_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"archers_level3":
			return Archers_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))

func set_selection_category(category : String):
	if category not in ["general", "heroes", "troops"]:
		assert(false, "ERROR - Attempted to select units for list, but selection category was invalid!")
		return
	
	current_category = category

func show_unit_selection(category : String, type : String):
	set_selection_category(category)
	
	if type not in ["heroes", "troops"]:
		assert(false, "ERROR: Attempted to build unit selection list, but type was not recognised! Type was: " + type)
		return

	unit_selection.refresh_list(faction, type)
	list_builder.visible = false
	unit_selection.visible = true

func hide_rule_warnings():
	general_rule_label.visible = false
	heroes_rule_label.visible = false
	troops_rule_label.visible = false

func refresh_save_button():
	# Show Save Button if:
		# list_name value != null
		# general != null
		# no more than two heroes
		# troops contains 4+ Infantry
		# total_points <= 300
	
	var validated = true
	
	if list_name == null:
		validated = false
	
	if general == null:
		general_rule_label.visible = true
		validated = false
	
	if heroes.size() > Army_List.MAX_HEROES:
		heroes_rule_label.visible = true
		validated = false
	
	var num_infantry = troops.count("infantry_level1") + troops.count("infantry_level2") + troops.count("infantry_level3")
	if num_infantry < Army_List.MIN_INFANTRY:
		troops_rule_label.visible = true
		validated = false
	
	if total_points > Army_List.MAX_POINTS:
		validated = false
	
	if validated:
		# Enable save button
		save_list_button.disabled = false
		save_list_button.self_modulate.a = 1
		return true
	else:
		# Disable save button
		save_list_button.disabled = true
		save_list_button.self_modulate.a = 0.6
		return false

func update_faction_ability_text():
	var passive_rule
	var faction_ability
	
	match self.faction:
		"humans":
			passive_rule = "Human Troops that are adjacent to allies gain +1 Damage when carrying out a Fight Order."
			faction_ability = "Human units count as 2 when determining control of objectives at the end of this turn."
		"elves":
			passive_rule = "Non-Cavalry Elves units that are still adjacent to enemies (including diagonally) after carrying out a Fight Order can receive a Move Order for 0 Order Points."
			faction_ability = "Pick 3 friendly Elves units, teleport them to any empty objective square."
		"orcs":
			passive_rule = "When carrying out a Fight Order, injured Orcs Troops add 5 to the number of dice they roll (to a maximum of their HP total)."
			faction_ability = "The first three Fight Orders issued this turn cost 0 Order Points."
		"undead":
			passive_rule = "Whenever an enemy unit dies within 4 of an Undead Hero, they return as a Zombie."
			faction_ability = "The first two March Orders issued this turn cost 0 Order Points and 0 Morale."
	
	faction_notes_label.text = "PASSIVE ABILITY (FREE):\n\n" + passive_rule + "\n\n" + "FACTION ABILITY (5 MORALE):\n\n" + faction_ability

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
	
	update_faction_ability_text()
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
	
	update_faction_ability_text()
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
	
	update_faction_ability_text()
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
	
	update_faction_ability_text()
	rebuild_units_in_list()

func _on_option_button_item_selected(index):
	match index:
		0:
			_on_humans_button_pressed()
		1:
			_on_elves_button_pressed()
		2:
			_on_orcs_button_pressed()
		3:
			_on_undead_button_pressed()

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/list_manager.tscn")

func validate_and_set_list_name(new_list_name):
	# Do not allow empty strings
	if len(new_list_name) < 1:
		list_name = null
		refresh_save_button()
		return false
	
	
	if new_list_name.to_lower()[0] not in ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z"]:
		list_name = null
		refresh_save_button()
		return false
	
	list_name = new_list_name.replace(" ", "_")
	
	refresh_save_button()
	return true

func _on_list_name_line_edit_text_changed(new_text : String):
	var result = validate_and_set_list_name(new_text)
	if !result:
		list_name_field.text = ""

func clear_unit(category : String, unit_name : String):
	match category:
		"general":
			self.general = null
		"heroes":
			self.heroes.erase(unit_name)
		"troops":
			self.troops.erase(unit_name)
	
	var points = get_unit_data_from_name(unit_name).points_cost
	total_points -= points
	
	rebuild_units_in_list()

func _on_close_button_pressed():
	# Close unit selection without adding a unit
	unit_selection.visible = false
	list_builder.visible = true

func add_hero_unit(unit_name : String):
	if unit_name not in ["warmaster", "wizard", "drummer", "cleric"]:
		assert(false, "ERROR - Attempted to add a hero to list, but the unit name was not recognised! Name was: " + unit_name)
		return
	
	if current_category == "general":
		print("Added " + unit_name + " as General!")
		self.general = unit_name
	elif current_category == "heroes" && self.heroes.size() <= 1:
		print("Added " + unit_name + " to Heroes!")
		self.heroes.append(unit_name)
	
	# Update total points
	var unit_data = get_unit_data_from_name(unit_name)
	self.total_points += unit_data.points_cost
	
	rebuild_units_in_list()
	_on_close_button_pressed()

func add_troop_unit(unit_name : String):
	if unit_name not in [
		"infantry_level1", "infantry_level2", "infantry_level3",
		"cavalry_level1", "cavalry_level2", "cavalry_level3",
		"archers_level1", "archers_level2", "archers_level3"
	]:
		assert(false, "ERROR - Attempted to add a troops unit to list, but the unit name was not recognised! Name was: " + unit_name)
		return
	
	if current_category == "troops":
		self.troops.append(unit_name)
		
	# Update total points
	var unit_data = get_unit_data_from_name(unit_name)
	self.total_points += unit_data.points_cost
	
	rebuild_units_in_list()
	_on_close_button_pressed()
	call_deferred("scroll_to_bottom")

func scroll_to_bottom():
	# Move to the bottom of the unit list to save the user some scrolling
	var scroll_bar = scroll_container.get_v_scroll_bar()
	scroll_bar.value = scroll_bar.max_value

func _on_warmaster_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("warmaster"))

func _on_wizard_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("wizard"))

func _on_drummer_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("drummer"))

func _on_cleric_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("cleric"))

func _on_infantry_level1_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("infantry_level1"))

func _on_infantry_level2_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("infantry_level2"))

func _on_infantry_level3_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("infantry_level3"))

func _on_cavalry_level1_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("cavalry_level1"))

func _on_cavalry_level2_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("cavalry_level2"))

func _on_cavalry_level3_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("cavalry_level3"))

func _on_archers_level1_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("archers_level1"))

func _on_archers_level2_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("archers_level2"))

func _on_archers_level3_button_pressed():
	unit_stats_panel.populate_stats_panel(get_unit_data_from_name("archers_level3"))

func _on_save_button_pressed():
	# One last validation
	var validated = refresh_save_button()
	if !validated:
		return
	
	# SAVE THE LIST AS JSON IN THE user:// PATH
	var output_dict = {
		"version": MenuGlobals.client_version,
		"faction": self.faction,
		"general": self.general,
		"heroes": self.heroes,
		"troops": self.troops
	}
	
	var json_string = JSON.stringify(output_dict)
	
	# Check that the army-lists folder exists
	var has_dir = DirAccess.dir_exists_absolute("user://army-lists")
	if !has_dir:
		# Create the army-lists folder
		DirAccess.make_dir_absolute("user://army-lists")
	
	var file = FileAccess.open("user://army-lists/" + list_name + ".json", FileAccess.WRITE)
	file.store_line(json_string)
	file.close()
	
	get_tree().change_scene_to_file("res://levels/list_manager.tscn")
