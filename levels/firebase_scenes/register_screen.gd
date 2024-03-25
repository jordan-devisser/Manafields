extends CanvasLayer

# BEFORE COMMUNICATING w/ FIREBASE:
# 2) Check that email address contains at least @ and .
# 3) Ensure that both passwords match, and are of suitable length

# ELSE: Remove text, red placeholder colour, notify user

# ON REGISTER CLICK:
# 1) Validate above.
# 3) Register user with email and password

# IF REGISTRATION SUCCESSFUL:
# 2) Log user out and redirect to Login screen

# IF REGISTRATION UNSUCCESSFUL:
# 1) Notify user of reason
#		- Email already in use
#		- Password issue

# FIELDS
@onready var email_field = $VBoxContainer2/PanelContainer/VBoxContainer/Email_Field
@onready var password_field = $VBoxContainer2/PanelContainer/VBoxContainer/Password_Field
@onready var password_repeat_field = $VBoxContainer2/PanelContainer/VBoxContainer/Password_Repeat_Field

# BUTTONS
@onready var back_button = $VBoxContainer2/HBoxContainer/Back_Button
@onready var register_button = $VBoxContainer2/HBoxContainer/Register_Button

@onready var warning_label = $Warning_Label

func _ready():
	Firebase.Auth.signup_succeeded.connect(_on_FirebaseAuth_signup_succeeded)
	Firebase.Auth.signup_failed.connect(_on_FirebaseAuth_signup_failed)

func _on_FirebaseAuth_signup_succeeded(auth):
	Firebase.Auth.send_account_verification_email()
	Firebase.Auth.logout()
	get_tree().change_scene_to_file("res://levels/firebase_scenes/login_screen.tscn")

func _on_FirebaseAuth_signup_failed(error_code, message):
	print("Signup failed, error code: " + str(error_code))
	print("\tMessage was: " + str(message))
	
	var pretty_message : String = ""
	
	match message:
		"INVALID_EMAIL": 
			pretty_message = "Email address was invalid!"
		"INVALID_PASSWORD": 
			pretty_message = "Password was invalid!"
		"WEAK_PASSWORD": 
			pretty_message = "Password was not strong enough!"
		_: 
			pretty_message = "(?)"
	
	warning_label.text = "Registration failed: " + pretty_message

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/firebase_scenes/login_screen.tscn")

func _on_register_button_pressed():
	if !form_valid():
		return
	
	warning_label.text = ""

	var email = email_field.text
	var password = password_field.text
	Firebase.Auth.signup_with_email_and_password(email, password)
	
func form_valid():
	var email = email_field.text
	var password = password_field.text
	var password_repeat = password_repeat_field.text
	
	# Email address is non-empty and contains at least @ and .
	if !(email.contains("@") && email.contains(".")):
		warning_label.text = "Please enter a valid email address."
		return false
	
	# Both passwords match, at least X characters long
	if password != password_repeat:
		warning_label.text = "Please ensure the passwords match."
		return false
	
	if password.length() < 7:
		warning_label.text = "Password too short - minimum 7 characters."
		return false
	
	return true
