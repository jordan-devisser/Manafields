extends Control

var allow_troops = false
var allow_heroes = false

func refresh_list(faction : String, allow_type : String):
	if allow_type == "heroes":
		allow_troops = false
		allow_heroes = true
	elif allow_type == "troops":
		allow_troops = true
		allow_heroes = false
	else:
		assert(false, "ERROR: Attempted to load unit list, but allowable type flag wasn't recognised!")
		return
	
	
	
	
