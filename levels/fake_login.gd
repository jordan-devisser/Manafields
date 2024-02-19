extends CanvasLayer

@onready var client_version_label = $Client_Version_Label

@onready var text_field = get_node("Panel/LineEdit")

var passcode_saved : bool = false
var saved_code : String = ""

var passcodes = [
	"4f0d12",
	"99a29b",
	"8b001b",
	"651a19",
	"2b7652",
	"c1c1b9",
	"0d506a",
	"c72aac",
	"62309b",
	"448ede",
	"175a3d",
	"01ce95",
	"2509b8",
	"c854c8",
	"ff14ea",
	"f00583",
	"7c25ad",
	"039d9d",
	"fe84a1",
	"72222f",
	"12729d",
	"cd16b7",
	"35169f",
	"920710",
	"537b80",
	"86d789",
	"bbfe18",
	"df1a91",
	"c5772b",
	"8e2029",
	"9aec4e",
	"7d5fc5",
	"8dd406",
	"420a5c",
	"585abb",
	"60afff",
	"93bcbc",
	"82ff2d",
	"d14a0e",
	"f03908",
	"b6da9e",
	"1b1c5d",
	"6056d4",
	"324c5a",
	"7edbc2",
	"939307",
	"glutthold"
]

func _init():
	check_for_existing_passcode()

func _ready():
	client_version_label.text = MenuGlobals.client_version

func _process(delta):
	if passcode_saved:
		check_passcode()

func check_passcode():
	if passcode_saved and saved_code in self.passcodes:
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	elif text_field.text.to_lower() in self.passcodes:
		if passcode_saved == false:
			save_passcode(text_field.text.to_lower())

		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	else:
		get_tree().quit()

func check_for_existing_passcode():
	var all_files = DirAccess.get_files_at("user://passcodes")
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://passcodes/" + file, FileAccess.READ)
			var contents = JSON.parse_string(this_file.get_as_text())
			
			if contents["passcode"] in self.passcodes:
				passcode_saved = true
				saved_code = contents["passcode"]

func save_passcode(passcode : String):
	# SAVE THE PASSCODE AS JSON IN THE user:// PATH
	var output_dict = {
		"passcode": passcode
	}
	
	var json_string = JSON.stringify(output_dict)
	
	# Check that the army-lists folder exists
	var has_dir = DirAccess.dir_exists_absolute("user://passcodes")
	if !has_dir:
		# Create the army-lists folder
		DirAccess.make_dir_absolute("user://passcodes")
	
	var file = FileAccess.open("user://passcodes/" + passcode + ".json", FileAccess.WRITE)
	file.store_line(json_string)
	file.close()

func _on_line_edit_text_submitted(new_text):
	check_passcode()

func _on_enter_button_pressed():
	check_passcode()
