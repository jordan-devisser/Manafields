extends CanvasLayer

@onready var client_version_label = $Client_Version_Label

# Called when the node enters the scene tree for the first time.
func _ready():
	client_version_label.text = MenuGlobals.client_version

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_play_local_button_pressed():
	get_tree().change_scene_to_file("res://levels/local_play_setup.tscn")

func _on_my_lists_button_pressed():
	get_tree().change_scene_to_file("res://levels/list_manager.tscn")

func _on_play_online_button_pressed():
	get_tree().change_scene_to_file("res://levels/online_play_setup.tscn")
