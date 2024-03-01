extends CanvasLayer

@onready var drop_down = $Save_Select_Panel/MarginContainer/VBoxContainer/Save_Select_Container/Save_Select_Dropdown
@onready var confirm_save_button = $Save_Select_Panel/MarginContainer/VBoxContainer/Save_Select_Container/Confirm_Save_Button

@onready var create_match_button = $Save_Select_Panel/MarginContainer/VBoxContainer/HBoxContainer/Create_Match_Button

var saves = {}
var confirmed_save = {}
var confirmed_state : Match_State

func _ready():
	create_match_button.visible = false
	refresh_saved_games()

func refresh_saved_games():
	drop_down.clear()
	
	var all_files = DirAccess.get_files_at("user://saves")

	var id : int = 0
	for file in all_files:
		if file.contains(".bin"):
			var this_file = FileAccess.open("user://saves/" + file, FileAccess.READ)
			var contents = Seriously.unpack_from_bytes(this_file.get_var(false))
			
			if !contents.has("client_version"):
				continue
			
			if contents["client_version"] != MenuGlobals.client_version:
				continue
			
			saves[id] = contents
			
			drop_down.add_item(contents.save_name + ": " + contents.p1_faction.to_pascal_case() + " (" + str(contents.p1_score) + ") vs " + contents.p2_faction.to_pascal_case() + " (" + str(contents.p2_score) + ")", id)

func _on_confirm_save_button_pressed():
	confirm_save_button.visible = false
	confirmed_save = saves[drop_down.get_selected_id()]
	confirmed_state = Match_State_Serialiser.match_state_from_dict(confirmed_save.match_state, false)
	
	create_match_button.disabled = false
	create_match_button.visible = true

func _on_create_match_button_pressed():
	MatchSettings.resume_state = confirmed_state
	MatchSettings.p1_army_list_basic = {} # Don't submit a list - match state already exists
	get_tree().change_scene_to_file("res://levels/create_game_screen.tscn")

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/online_play_setup.tscn")
