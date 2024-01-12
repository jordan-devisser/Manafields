extends CanvasLayer

@onready var text_field = get_node("Panel/LineEdit")

var passcodes = ["glutthold"]

func check_passcode():
	if text_field.text.to_lower() in self.passcodes:
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	else:
		get_tree().quit()

func _on_line_edit_text_submitted(new_text):
	check_passcode()

func _on_enter_button_pressed():
	check_passcode()
