extends HBoxContainer

signal add_button_pressed
signal delete_button_pressed

@onready var button : Button = get_node("Item_Button")
@onready var delete_button : Button = get_node("Delete_Button")

var unit = null

# Called when the node enters the scene tree for the first time.
func _ready():
	clear_selection()

func select_unit(unit_data : Unit):
	unit = unit_data
	delete_button.visible = true
	button.text = unit.unit_name.to_upper() + " (" + str(unit.points_cost) + ")"
	button.add_theme_font_size_override("font_size", 13)
	button.icon = GlobalTextures.STATIC_TEXTURES[unit.faction][unit.unit_name]

func clear_selection():
	unit = null
	delete_button.visible = false
	button.add_theme_font_size_override("font_size", 24)
	button.text = "+"
	button.icon = null

func _on_item_button_pressed():
	if unit == null:
		emit_signal("add_button_pressed")

func _on_delete_button_pressed():
	emit_signal("delete_button_pressed")
