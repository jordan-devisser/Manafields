extends VBoxContainer

@onready var entry_prefab = preload("res://prefabs/ui_prefabs/leaderboard_entry.tscn")

func init_leaderboard(data : Array):
	# RECEIVE SORTED LEADERBOARD DATA
	# For the top 5, create leaderboard entries (use FirebaseHelper autoload to resolve uid's into displayNames)
	# Then, create a separator
	# After that, find the entry for the logged-in player (if one exists) and create an entry
	
	if data.size() == 0:
		return
	
	var local_player = null
	var local_place_num = -1
	
	var i = 1
	for entry in data:
		# Don't include local player again if they are already in the top 5
		if entry.uid == MenuGlobals.firebase_uid && i > 5:
			local_player = entry
			local_place_num = i
		i += 1
	
	for index in range(0, min(data.size(), 5)):
		var display_name = await FirebaseHelpers.get_display_name_from_uid(data[index].uid)
		var entry = entry_prefab.instantiate()
		add_child(entry)
		entry.init_entry(index + 1, display_name, data[index].wins)
	
	if local_player != null:
		var entry = entry_prefab.instantiate()
		add_child(entry)
		entry.init_entry(local_place_num, "(YOU)", local_player.wins)
	
	
