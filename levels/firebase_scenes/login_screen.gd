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

var userdata : FirebaseUserData = null

func _ready():
	Firebase.Auth.login_succeeded.connect(_on_FirebaseAuth_login_succeeded)
	Firebase.Auth.login_failed.connect(_on_FirebaseAuth_login_failed)
	Firebase.Auth.userdata_received.connect(_on_FirebaseAuth_userdata_received)

func _on_FirebaseAuth_userdata_received(userdata : FirebaseUserData):
	print("Received user data!")
	self.userdata = userdata
	
	# Ensure that the user has verified their email address
	var verified = self.userdata.email_verified
	if !verified:
		Firebase.Auth.send_account_verification_email()
		Firebase.Auth.logout()
		password_field.text = ""
		warning_label.text = "We have sent an email to your address to verify your account, please follow the link."
		return
	
	# Check for existing PlayerData record
	var player_data : FirestoreDocument = await get_player_data(userdata.local_id)
	
	# If it exists, cache the data and navigate to Main Menu
	if player_data != null:
		MenuGlobals.display_name = player_data.doc_fields.displayName
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	
	# If it does not exist, navigate to Profile Setup
	else:
		get_tree().change_scene_to_file("res://levels/firebase_scenes/profile_setup_screen.tscn")

func _on_FirebaseAuth_login_succeeded(auth):
	print("Login successful!")
	
	MenuGlobals.firebase_uid = auth.localid
	print("Saved Firebase uid " + MenuGlobals.firebase_uid)
	
	# Call this to kick off the userdata_received signal, where this procedure continues
	Firebase.Auth.get_user_data()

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
	var collection : FirestoreCollection = Firebase.Firestore.collection("player-data")
	var document_task : FirestoreTask = collection.get_doc(id)
	var document : FirestoreDocument = await document_task.get_document
	
	return document

func _on_register_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/register_screen.tscn")

func _on_forgot_password_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/forgot_password_screen.tscn")

func _on_password_field_text_submitted(new_text):
	# User pressed Enter
	_on_login_button_pressed()
