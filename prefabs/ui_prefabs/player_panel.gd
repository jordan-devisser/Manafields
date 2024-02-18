extends VBoxContainer

@onready var order_points_container = get_node("HBoxContainer").get_node("Order_Points_Container")
@onready var morale_points_container = get_node("Morale_Points_Container")

@onready var user_texture = get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture")
@onready var score_label = get_node("HBoxContainer").get_node("VBoxContainer").get_node("Score_Panel").get_node("Score_Label")

@onready var status_icon = $HBoxContainer/VBoxContainer/Container/Profile_Frame/Online_Status_Icon
@onready var grey_icon = preload("res://art/ui/status_icon_unknown.png")
@onready var green_icon = preload("res://art/ui/status_icon_online.png")
@onready var red_icon = preload("res://art/ui/status_icon_offline.png")

@onready var TEXTURES = {
	"humans": {
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/humans/human_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/humans/human_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/humans/human_cleric_no_anim.png")
	},
	"elves": {
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/elves/elf_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/elves/elf_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cleric_no_anim.png")
	},
	"orcs": {
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cleric_no_anim.png")
	},
	"undead": {
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/undead/undead_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/undead/undead_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cleric_no_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/no_anims/undead/undead_zombie_no_anim.png")
	}	
}

func update_player_panel(num_order_points : int, num_morale_points : int, num_score : int, opponent_score : int, faction : String, general_unit_name : String):
	order_points_container.update_order_points(num_order_points)
	morale_points_container.update_morale_points(num_morale_points)
	score_label.text = "Score: " + str(num_score)

	if faction in ["elves", "humans", "orcs", "undead"]:
		user_texture.texture = TEXTURES[faction][general_unit_name]

func show_status_icon(show_icon : bool):
	if show_icon:
		status_icon.visible = true
	else:
		status_icon.visible = false

func update_status_icon(is_connected : bool):
	if is_connected:
		status_icon.texture = green_icon
	else:
		status_icon.texture = red_icon
