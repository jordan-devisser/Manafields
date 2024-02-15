extends CanvasLayer

@onready var drop_down = get_node("List_Select_Panel/MarginContainer/VBoxContainer/List_Select_Container/List_Select_Dropdown")

@onready var create_button = get_node("List_Select_Panel/MarginContainer/VBoxContainer/HBoxContainer/Create_Match_Button")
@onready var join_button = get_node("List_Select_Panel/MarginContainer/VBoxContainer/HBoxContainer/Join_Match_Button")

@onready var confirm_button = get_node("List_Select_Panel/MarginContainer/VBoxContainer/List_Select_Container/Confirm_List_Button")

@onready var ICONS = {
	"humans": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
	"elves": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
	"orcs": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
	"undead": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png")
}

var confirmed_list = null
var unpacked_army_lists = {}

var no_saved_lists : bool = false

func _ready():
	refresh_saved_lists()

func _process(delta):
	if no_saved_lists:
		get_tree().change_scene_to_file("res://levels/list_manager.tscn")
	
	if confirmed_list == null:
		create_button.disabled = true
		join_button.disabled = true
		
		create_button.self_modulate.a = 0.6
		join_button.self_modulate.a = 0.6
	else:
		create_button.disabled = false
		join_button.disabled = false
		
		create_button.self_modulate.a = 1
		join_button.self_modulate.a = 1

func refresh_saved_lists():
	drop_down.clear()
	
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
			
			# Create an item in the drop down for this list
			drop_down.add_icon_item(ICONS[contents["faction"]], file.replace(".json", ""))

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_confirm_list_button_pressed():
	confirmed_list = unpacked_army_lists[drop_down.get_item_text(drop_down.get_item_index(drop_down.get_selected_id())) + ".json"]
	confirm_button.visible = false


func _on_create_match_button_pressed():
	# TODO:
	# Record list in MatchSettings as p1_army_list_basic
	# Set MatchSettings.is_online_game to true
	# Navigate to Server / Awaiting player 2 lobby level
	
	# REMEMBER:
	# This player will be the server, with the local server logic
	# They will need to receive the other player's list to set up the game
	# Remember that the Godot client server logic needs to broadcast state at all times
	
	# Also remember to correctly assign local_player_index on the client!
	pass

func _on_join_match_button_pressed():
	# TODO:
	# Record list in MatchSettings as p2_army_list_basic
	# Set MatchSettings.is_online_game to true
	# Navigate to Join With Code level
	
	# REMEMBER:
	# This player will need to have a local server facade rather than true local server logic
	# At that threshold, this player's client should flip grid state on INBOUND game state, and flip it again for OUTBOUND
	
	# Also remember to correctly assign local_player_index on the client!
	pass
