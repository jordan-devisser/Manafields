extends CanvasLayer

@onready var client_version_label = $Client_Version_Label
@onready var user_label = $User_Label

@onready var leaderboard = $Leaderboard_Container

# Called when the node enters the scene tree for the first time.
func _ready():
	client_version_label.text = MenuGlobals.client_version
	user_label.text = "Logged in as: " + MenuGlobals.display_name
	
	# If the main menu data has not been pulled at all this session, or not for five minutes, allow refresh
	if MenuGlobals.last_update_time == null || Time.get_unix_time_from_system() - MenuGlobals.last_update_time > 300:
		MenuGlobals.last_update_time = Time.get_unix_time_from_system()
	
		MenuGlobals.leaderboard_dict = await FirebaseHelpers.get_leaderboard()
		MenuGlobals.faction_winrate_dict = await FirebaseHelpers.get_faction_winrates()

	leaderboard.init_leaderboard(MenuGlobals.leaderboard_dict)
	init_faction_stats(MenuGlobals.faction_winrate_dict)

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

func init_faction_stats(dict : Dictionary):
	# For each faction, update:
	#	- Winrate %
	# 	- Num wins, losses & mirrors
	
	var humans_wr_label = $Faction_Data_Container/Humans_Container/VBoxContainer/HBoxContainer/Winrate_Results_Label
	var humans_wlm_label = $Faction_Data_Container/Humans_Container/VBoxContainer/Results_Label
	
	humans_wr_label.text = str(dict.humans.winrate) + "%"
	humans_wlm_label.text = str(dict.humans.wins) + " / " + str(dict.humans.losses) + " / " + str(dict.humans.mirrors)
	
	var elves_wr_label = $Faction_Data_Container/Elves_Container/VBoxContainer/HBoxContainer/Winrate_Results_Label
	var elves_wlm_label = $Faction_Data_Container/Elves_Container/VBoxContainer/Results_Label
	
	elves_wr_label.text = str(dict.elves.winrate) + "%"
	elves_wlm_label.text = str(dict.elves.wins) + " / " + str(dict.elves.losses) + " / " + str(dict.elves.mirrors)
	
	var orcs_wr_label = $Faction_Data_Container/Orcs_Container/VBoxContainer/HBoxContainer/Winrate_Results_Label
	var orcs_wlm_label = $Faction_Data_Container/Orcs_Container/VBoxContainer/Results_Label
	
	orcs_wr_label.text = str(dict.orcs.winrate) + "%"
	orcs_wlm_label.text = str(dict.orcs.wins) + " / " + str(dict.orcs.losses) + " / " + str(dict.orcs.mirrors)
	
	var undead_wr_label = $Faction_Data_Container/Undead_Container/VBoxContainer/HBoxContainer/Winrate_Results_Label
	var undead_wlm_label = $Faction_Data_Container/Undead_Container/VBoxContainer/Results_Label
	
	undead_wr_label.text = str(dict.undead.winrate) + "%"
	undead_wlm_label.text = str(dict.undead.wins) + " / " + str(dict.undead.losses) + " / " + str(dict.undead.mirrors)
