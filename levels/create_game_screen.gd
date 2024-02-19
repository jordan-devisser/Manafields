extends CanvasLayer

var join_code : String = ""
@onready var join_code_label = $List_Select_Panel/MarginContainer/CenterContainer/VBoxContainer/Join_Code_Label

func _ready():
	NetworkSettings.create_game(MatchSettings.p1_army_list_basic)

func _process(delta):
	if NetworkSettings.room != null && join_code == "":
		join_code = str(NetworkSettings.room.id)
		show_join_code()

func show_join_code():
	join_code_label.text = "[center]" + join_code + "[/center]"

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
