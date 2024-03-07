extends CanvasLayer

@onready var p1_drop_down = get_node("Player_1_List_Select_Panel/MarginContainer/Control/List_Select_Dropdown")
@onready var p2_drop_down = get_node("Player_2_List_Select_Panel/MarginContainer/Control/List_Select_Dropdown")

@onready var p1_selection_ui = p1_drop_down.get_parent()
@onready var p2_selection_ui = p2_drop_down.get_parent()

@onready var p1_hide_label = get_node("Player_1_List_Select_Panel/MarginContainer/Player_List_Secret_Label")
@onready var p2_hide_label = get_node("Player_2_List_Select_Panel/MarginContainer/Player_List_Secret_Label")

@onready var start_button = get_node("Start_Button")

@onready var scenario_dropdown = $Scenario_Select_Panel/MarginContainer/VBoxContainer/Scenario_Select_Dropdown

var p1_confirmed_list = null
var p2_confirmed_list = null

var unpacked_army_lists = {}

func _ready():
	hide_player(2)
	refresh_saved_lists()

func _process(delta):
	if p1_confirmed_list == null || p2_confirmed_list == null:
		start_button.disabled = true
		start_button.self_modulate.a = 0.6
	else:
		start_button.disabled = false
		start_button.self_modulate.a = 1

func hide_player(player : int):
	match player:
		1:
			p1_selection_ui.visible = false
			p1_hide_label.visible = true
		2:
			p2_selection_ui.visible = false
			p2_hide_label.visible = true

func refresh_saved_lists():
	p1_drop_down.clear()
	p2_drop_down.clear()
	
	var all_files = DirAccess.get_files_at("user://army-lists")
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://army-lists/" + file, FileAccess.READ)
			var contents = JSON.parse_string(this_file.get_as_text())
			unpacked_army_lists[file] = contents
			
			# Create an item in both player drop-downs for this list
			p1_drop_down.add_icon_item(GlobalTextures.STATIC_TEXTURES[contents["faction"]].infantry_level2, file.replace(".json", ""))
			p2_drop_down.add_icon_item(GlobalTextures.STATIC_TEXTURES[contents["faction"]].infantry_level2, file.replace(".json", ""))

func _on_list_button_pressed(path : String):
	print(path)

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_player_1_confirm_button_pressed():
	p1_confirmed_list = unpacked_army_lists[p1_drop_down.get_item_text(p1_drop_down.get_item_index(p1_drop_down.get_selected_id())) + ".json"]
	hide_player(1)
	p2_hide_label.visible = false
	p2_selection_ui.visible = true

func _on_player_2_confirm_button_pressed():
	p2_confirmed_list = unpacked_army_lists[p2_drop_down.get_item_text(p2_drop_down.get_item_index(p2_drop_down.get_selected_id())) + ".json"]
	hide_player(2)
	p1_hide_label.text = "Faction: " + p1_confirmed_list["faction"].split()[0].to_upper() + p1_confirmed_list["faction"].substr(1, -1)
	p2_hide_label.text = "Faction: " + p2_confirmed_list["faction"].split()[0].to_upper() + p2_confirmed_list["faction"].substr(1, -1)

func _on_start_button_pressed():
	if scenario_dropdown.get_selected_id() == 0:
		MatchSettings.scenario = "the_clearing"
	elif scenario_dropdown.get_selected_id() == 1:
		MatchSettings.scenario = "the_tombstones"
	elif scenario_dropdown.get_selected_id() == 2:
		MatchSettings.scenario = "the_ritual_grounds"
	elif scenario_dropdown.get_selected_id() == 3:
		MatchSettings.scenario = "the_crucible"
	elif scenario_dropdown.get_selected_id() == 4:
		MatchSettings.scenario = "the_temple"
	elif scenario_dropdown.get_selected_id() == 5:
		MatchSettings.scenario = "the_prison"
	
	MatchSettings.is_hotseat_game = true
	MatchSettings.p1_army_list_basic = p1_confirmed_list
	MatchSettings.p2_army_list_basic = p2_confirmed_list
	get_tree().change_scene_to_file("res://levels/default_level.tscn")
