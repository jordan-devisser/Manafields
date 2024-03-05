extends CanvasLayer

@onready var drop_down = $Save_Select_Panel/MarginContainer/VBoxContainer/Save_Select_Container/Save_Select_Dropdown
@onready var delete_button = $Save_Select_Panel/MarginContainer/VBoxContainer/Save_Select_Container/Delete_Button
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
	var out_of_date = []

	var id : int = 0
	for file in all_files:
		if file.contains(".bin"):
			var this_file = FileAccess.open("user://saves/" + file, FileAccess.READ)
			var contents = Seriously.unpack_from_bytes(this_file.get_var(false))
			
			if !contents.has("client_version"):
				out_of_date.append(file)
				continue
			
			if contents["client_version"] != MenuGlobals.client_version:
				out_of_date.append(file)
				continue
			
			# Add filepath for easy deleting
			contents["filepath"] = file
			
			saves[id] = contents
			drop_down.add_item(contents.save_name + ": " + contents.p1_faction.to_pascal_case() + " (" + str(contents.p1_score) + ") vs " + contents.p2_faction.to_pascal_case() + " (" + str(contents.p2_score) + ")", id)
			
			id += 1
	
	# Delete all out of date saves
	for file in out_of_date:
		delete_save(file)
	
	if id == 0:
		# No saves found, buttons
		delete_button.visible = false
		confirm_save_button.visible = false

func _on_confirm_save_button_pressed():
	confirm_save_button.visible = false
	delete_button.visible = false
	confirmed_save = saves[drop_down.get_selected_id()]
	confirmed_state = Match_State_Serialiser.match_state_from_dict(confirmed_save.match_state, false)
	
	create_match_button.disabled = false
	create_match_button.visible = true

func _on_create_match_button_pressed():
	if confirmed_state.scenario is Scenario_The_Clearing:
		MatchSettings.scenario = "the_clearing"
	elif confirmed_state.scenario is Scenario_The_Tombstones:
		MatchSettings.scenario = "the_tombstones"
	
	MatchSettings.resume_state = confirmed_state
	MatchSettings.p1_army_list_basic = {} # Don't submit a list - match state already exists
	get_tree().change_scene_to_file("res://levels/create_game_screen.tscn")

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/online_play_setup.tscn")

func _on_delete_button_pressed():
	delete_save(saves[drop_down.get_selected_id()].filepath)
	get_tree().reload_current_scene()

func delete_save(filepath : String):
	var dir = DirAccess.open("user://saves")
	dir.remove(filepath)
