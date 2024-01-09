extends HBoxContainer

signal add_button_pressed
signal delete_button_pressed

@onready var button = get_node("Item_Button")
@onready var delete_button = get_node("Delete_Button")

var unit = null

@onready var TEXTURES = {
	"humans": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/humans/human_infantry_idle.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/humans/human_cavalry_idle.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/humans/human_archers_idle.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/humans/human_warmaster_idle.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/humans/human_wizard_idle.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/humans/human_drummer_idle.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/humans/human_cleric_idle.png")
	},
	"elves": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cleric_idle_anim.png")
	},
	"orcs": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cleric_idle_anim.png")
	},
	"undead": {
		'infantry': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_infantry_idle_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cavalry_idle_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_archer_idle_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_warmaster_idle_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_wizard_idle_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_drummer_idle_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cleric_idle_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/idle_anims/undead/undead_zombie_idle_anim.png")
	}	
}

# Called when the node enters the scene tree for the first time.
func _ready():
	delete_button.visible = false

func select_unit(unit_data : Unit):
	unit = unit_data
	delete_button.visible = true
	button.text = unit.unit_name + " (" + str(unit.points_cost) + ")"
	button.icon = TEXTURES[unit.faction][unit.name]

func clear_selection():
	unit = null
	delete_button.visible = false
	button.text = "+"
	button.icon = null

func _on_item_button_pressed():
	emit_signal("add_button_pressed")

func _on_delete_button_pressed():
	emit_signal("delete_button_pressed")
