extends CanvasLayer

@onready var p1_drop_down = get_node("Player_1_List_Select_Panel/MarginContainer/Control/List_Select_Dropdown")
@onready var p2_drop_down = get_node("Player_2_List_Select_Panel/MarginContainer/Control/List_Select_Dropdown")

@onready var p1_selection_ui = p1_drop_down.get_parent()
@onready var p2_selection_ui = p2_drop_down.get_parent()

@onready var p1_hide_label = get_node("Player_1_List_Select_Panel/MarginContainer/Player_List_Secret_Label")
@onready var p2_hide_label = get_node("Player_2_List_Select_Panel/MarginContainer/Player_List_Secret_Label")

@onready var start_button = get_node("Start_Button")

@onready var ICONS = {
	"humans": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
	"elves": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
	"orcs": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
	"undead": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png")
}

var p1_confirmed_list = null
var p2_confirmed_list = null

var unpacked_army_lists = {}

var no_saved_lists : bool = false

func _ready():
	hide_player(2)
	refresh_saved_lists()

func _process(delta):
	if no_saved_lists:
		get_tree().change_scene_to_file("res://levels/list_manager.tscn")
	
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
	
	if !DirAccess.dir_exists_absolute("user://army-lists"):
		no_saved_lists = true
		return
	
	var all_files = DirAccess.get_files_at("user://army-lists")
	
	if all_files.size() == 0:
		get_tree().change_scene_to_file("res://levels/list_manager.tscn")
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://army-lists/" + file, FileAccess.READ)
			var contents = JSON.parse_string(this_file.get_as_text())
			unpacked_army_lists[file] = contents
			
			# Create an item in both player drop-downs for this list
			p1_drop_down.add_icon_item(ICONS[contents["faction"]], file.replace(".json", ""))
			p2_drop_down.add_icon_item(ICONS[contents["faction"]], file.replace(".json", ""))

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
	MatchSettings.is_hotseat_game = true
	MatchSettings.p1_army_list_basic = p1_confirmed_list
	MatchSettings.p2_army_list_basic = p2_confirmed_list
	get_tree().change_scene_to_file("res://levels/default_level.tscn")
