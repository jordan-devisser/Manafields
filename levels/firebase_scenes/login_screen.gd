extends CanvasLayer

# Locally validate an email / password combination
# If valid, attempt login with Firebase

# SUCCESSFUL:
#	- Check for PlayerData record
#	- If exists: 
#		- Cache player data (display name, profile picture ID)
#		- Navigate to Main Menu
#	- If doesn't exist:
#		- Navigate to Profile Setup

# UNSUCCESSFUL:
#	- Notify user of reason.

# FIELDS
@onready var email_field = $VBoxContainer2/PanelContainer/VBoxContainer/Email_Field
@onready var password_field = $VBoxContainer2/PanelContainer/VBoxContainer/Password_Field

# BUTTONS
@onready var forgot_password_button = $VBoxContainer2/PanelContainer/VBoxContainer/HBoxContainer/Forgot_Password_Button
@onready var login_button = $VBoxContainer2/VBoxContainer/Login_Button
@onready var register_button = $VBoxContainer2/VBoxContainer/Register_Button

@onready var warning_label = $Warning_Label

func _ready():
	Firebase.Auth.login_succeeded.connect(_on_FirebaseAuth_login_succeeded)
	Firebase.Auth.login_failed.connect(_on_FirebaseAuth_login_failed)

func _on_FirebaseAuth_login_succeeded(auth):
	print("Login successful!")
	
	MenuGlobals.firebase_uid = auth.localid
	print("Saved Firebase uid " + MenuGlobals.firebase_uid)
	
	# Check for existing PlayerData record
	var data = await get_player_data(auth.localid)
	
	# If it exists, cache the data and navigate to Main Menu
	if data != null:
		MenuGlobals.display_name = data.doc_fields.displayName
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	
	# If it does not exist, navigate to Profile Setup
	else:
		get_tree().change_scene_to_file("res://levels/firebase_scenes/profile_setup_screen.tscn")

func _on_FirebaseAuth_login_failed(error_code, message):
	print("Login failed, error code: " + str(error_code))
	print("\tMessage was: " + str(message))
	
	var pretty_message : String = ""
	
	match message:
		"INVALID_EMAIL": 
			pretty_message = "Email address was invalid!"
		"EMAIL_NOT_FOUND":
			pretty_message = "Could not find that user!"
		"INVALID_LOGIN_CREDENTIALS":
			pretty_message = "Could not find that user!"
		"INVALID_PASSWORD": 
			pretty_message = "Password was invalid!"
		"WEAK_PASSWORD": 
			pretty_message = "Password was not strong enough!"
		_: 
			pretty_message = "(?)"
	
	warning_label.text = "Login failed: " + pretty_message

func _on_login_button_pressed():
	if !form_valid():
		return
	
	warning_label.text = ""
	
	var email = email_field.text
	var password = password_field.text
	Firebase.Auth.login_with_email_and_password(email, password)

func form_valid():
	var email = email_field.text
	var password = password_field.text
	
	if !(email.contains("@") && email.contains(".")):
		warning_label.text = "Please enter a valid email address."
		return false
	
	if password == "":
		warning_label.text = "Please enter a valid password."
		return false
	
	return true

func get_player_data(id : String):
	var query : FirestoreQuery = FirestoreQuery.new()
	
	query.from("player-data")
	query.where("userID", FirestoreQuery.OPERATOR.EQUAL, id)
	query.limit(1)
	
	var result : Array = await Firebase.Firestore.query(query).result_query

	if result.size() > 0:
		return result[0]
	else:
		return null

func _on_register_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/register_screen.tscn")

func _on_forgot_password_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/forgot_password_screen.tscn")
