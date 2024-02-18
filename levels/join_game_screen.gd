extends CanvasLayer

@onready var text_field = $List_Select_Panel/MarginContainer/HBoxContainer/LineEdit

func attempt_join():
	var join_code = text_field.text
	NetworkSettings.join_game(MatchSettings.p2_army_list_basic, join_code)

func _on_join_button_pressed():
	if text_field.text != "":
		attempt_join()

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
