extends CanvasLayer

@onready var text_field = get_node("Panel/LineEdit")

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
	"glutthold"
]

func check_passcode():
	if text_field.text.to_lower() in self.passcodes:
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	else:
		get_tree().quit()

func _on_line_edit_text_submitted(new_text):
	check_passcode()

func _on_enter_button_pressed():
	check_passcode()
