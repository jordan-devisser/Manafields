extends CanvasLayer

@onready var client_version_label = $Client_Version_Label
@onready var user_label = $User_Label

@onready var leaderboard = $Leaderboard_Container

# Called when the node enters the scene tree for the first time.
func _ready():
	client_version_label.text = MenuGlobals.client_version
	user_label.text = "Logged in as: " + MenuGlobals.display_name
	
	# Initialise the leaderboard
	var leaderboard_dict = await FirebaseHelpers.get_leaderboard()
	leaderboard.init_leaderboard(leaderboard_dict)

	FirebaseHelpers.submit_player_win()
	FirebaseHelpers.submit_faction_win("orcs", "humans")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_play_local_button_pressed():
	if army_available():
		get_tree().change_scene_to_file("res://levels/local_play_setup.tscn")
	else:
		get_tree().change_scene_to_file("res://levels/list_manager.tscn")

func _on_my_lists_button_pressed():
	get_tree().change_scene_to_file("res://levels/list_manager.tscn")

func _on_play_online_button_pressed():
	if army_available():
		get_tree().change_scene_to_file("res://levels/online_play_setup.tscn")
	else:
		get_tree().change_scene_to_file("res://levels/list_manager.tscn")

func army_available():
	if !DirAccess.dir_exists_absolute("user://army-lists"):
		return false
		
	var all_files = DirAccess.get_files_at("user://army-lists")

	var valid_list_count : int = 0
	var lists_for_removal = []
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://army-lists/" + file, FileAccess.READ)
			var contents = JSON.parse_string(this_file.get_as_text())
			
			# Validate list, add path to delete queue if not validated and skip this iteration
			var validated = Basic_List_Validator.list_is_valid(contents)
			if !validated:
				lists_for_removal.append(file)
			else:
				valid_list_count += 1
	
	# Avoid deleting items when iterating over the list above
	var saves = null
	for list in lists_for_removal:
		print("MAIN MENU: DELETED AN OUT OF DATE LIST")
		if saves == null: 
			saves = DirAccess.open("user://army-lists")
		saves.remove(list)
	
	return valid_list_count > 0
