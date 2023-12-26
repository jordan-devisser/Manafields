extends Control

@onready var frame : TextureButton = get_node("Stats_Frame_Button")

@onready var unit_sprite : TextureRect = get_node("Backdrop/Unit_Sprite")

@onready var armour_icon : TextureRect = frame.get_node("Armour_Mini_Stat")
@onready var armour_label : Label = armour_icon.get_node("Armour_Mini_Label")

@onready var health_icon : TextureRect = frame.get_node("Health_Mini_Stat")
@onready var health_label : Label = health_icon.get_node("Health_Mini_Label")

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

func _ready():
	disable_frame()

func disable_frame():
	frame.disabled = true
	frame.modulate.a = 0.6
	
	unit_sprite.modulate.a = 0
	armour_icon.modulate.a = 0
	health_icon.modulate.a = 0

func enable_frame(unit_data : Unit, armour_buff : bool):
	# 1) Enable the frame
	frame.disabled = false
	frame.modulate.a = 1
	
	# 2) Load correct sprite and make it visible
	unit_sprite.texture = TEXTURES[unit_data.faction][unit_data.unit_name]
	unit_sprite.modulate.a = 1
	
	# 3) Initialise health text as white, set to red if HP total is below half, then make health label visible
	var current_health = unit_data.hp_total - unit_data.hp_lost
	health_label.text = str(current_health)
	
	if current_health <= unit_data.hp_total / 2:
		health_label.add_theme_color_override("font_color", Color.RED)
	else:
		health_label.add_theme_color_override("font_color", Color.WHITE)
	
	health_icon.modulate.a = 1
	
	# 4) Determine the unit's armour value, add 1 if armour_buff is true. Set text to green if buff is true, then make label visible
	var armour = unit_data.armour
	
	if armour_buff:
		armour += 1
		armour_label.add_theme_color_override("font_color", Color.GREEN)
	else:
		armour_label.add_theme_color_override("font_color", Color.WHITE)
	
	armour_label.text = str(armour) + "+"
	armour_icon.modulate.a = 1
	
