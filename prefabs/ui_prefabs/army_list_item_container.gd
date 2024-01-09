extends HBoxContainer

signal add_button_pressed
signal delete_button_pressed

@onready var button : Button = get_node("Item_Button")
@onready var delete_button : Button = get_node("Delete_Button")

var unit = null

@onready var TEXTURES = {
	"humans": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/humans/human_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/humans/human_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/humans/human_cleric_no_anim.png")
	},
	"elves": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/elves/elf_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/elves/elf_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cleric_no_anim.png")
	},
	"orcs": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cleric_no_anim.png")
	},
	"undead": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/undead/undead_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/undead/undead_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cleric_no_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/no_anims/undead/undead_zombie_no_anim.png")
	}	
}

# Called when the node enters the scene tree for the first time.
func _ready():
	clear_selection()

func select_unit(unit_data : Unit):
	unit = unit_data
	delete_button.visible = true
	button.text = unit.unit_name.to_upper() + " (" + str(unit.points_cost) + ")"
	button.add_theme_font_size_override("font_size", 13)
	button.icon = TEXTURES[unit.faction][unit.unit_name]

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
