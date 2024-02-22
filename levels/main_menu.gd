extends CanvasLayer

@onready var client_version_label = $Client_Version_Label

# Called when the node enters the scene tree for the first time.
func _ready():
	client_version_label.text = MenuGlobals.client_version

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
	if not all_files:
		return false
			
	return true
