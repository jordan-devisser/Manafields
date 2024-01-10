extends HBoxContainer

signal list_button_pressed(path : String)
signal list_edit_button_pressed(path : String)
signal list_delete_button_pressed(path : String)

@onready var item_button : Button = get_node("Item_Button")
@onready var edit_button : Button = get_node("Edit_Button")
@onready var delete_button : Button = get_node("Delete_Button")

@onready var grey_stylebox = preload("res://prefabs/ui_prefabs/nine_patch_buttons/default_nine_patch_button.tres")
@onready var gold_stylebox = preload("res://prefabs/ui_prefabs/nine_patch_buttons/gold_nine_patch_button.tres")

@onready var ICONS = {
	"humans": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
	"elves": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
	"orcs": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
	"undead": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png")
}

var list_name : String

func _ready():
	set_item_grey()
	pass

func set_list_path(list_path : String):
	list_name = list_path.replace(".json", "")
	item_button.add_theme_font_size_override("font_size", 11)
	item_button.text = list_name

func set_list_faction(faction : String):
	item_button.icon = ICONS[faction]

func set_read_only():
	item_button.add_theme_font_size_override("font_size", 24)
	item_button.text = "+"
	set_item_gold()
	delete_button.visible = false
	edit_button.visible = false

func set_item_grey():
	item_button.add_theme_stylebox_override("normal", grey_stylebox)
	item_button.add_theme_stylebox_override("hover", grey_stylebox)
	item_button.add_theme_stylebox_override("focus", grey_stylebox)

func set_item_gold():
	item_button.add_theme_stylebox_override("normal", gold_stylebox)
	item_button.add_theme_stylebox_override("hover", gold_stylebox)
	item_button.add_theme_stylebox_override("focus", gold_stylebox)

func _on_item_button_pressed():
	if list_name != null:
		emit_signal("list_button_pressed", list_name + ".json")
	else:
		emit_signal("list_button_pressed", "")

func _on_edit_button_pressed():
	emit_signal("list_edit_button_pressed", list_name + ".json")

func _on_delete_button_pressed():
	emit_signal("list_delete_button_pressed", list_name + ".json")
