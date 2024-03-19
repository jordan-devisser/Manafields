extends CanvasLayer

@onready var email_field = $VBoxContainer2/PanelContainer/VBoxContainer/Email_Field
@onready var warning_label = $Warning_Label

func _on_submit_button_pressed():
	if !form_valid():
		return
		
	var email = email_field.text
	Firebase.Auth.send_password_reset_email(email)
	get_tree().change_scene_to_file("res://levels/firebase_scenes/login_screen.tscn")

func form_valid():
	var email = email_field.text
	
	if !(email.contains("@") && email.contains(".")):
		warning_label.text = "Please enter a valid email address!"
		return false
	
	return true

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/login_screen.tscn")
