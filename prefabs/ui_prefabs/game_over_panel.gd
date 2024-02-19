extends VBoxContainer

@onready var winner_sprite = get_node("Panel/MarginContainer/VBoxContainer/HBoxContainer/Winner_Sprite")
@onready var loser_sprite = get_node("Panel/MarginContainer/VBoxContainer/HBoxContainer/Loser_Sprite")

@onready var winner_score_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/Winner_Score")
@onready var loser_score_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/Loser_Score")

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

func init_game_over_panel(winner_faction : String, winner_general_name : String, winner_score : int, loser_faction : String, loser_general_name : String, loser_score : int):
	winner_sprite.texture = TEXTURES[winner_faction][winner_general_name]
	loser_sprite.texture = TEXTURES[loser_faction][loser_general_name]
	
	winner_score_label.text = str(winner_score)
	loser_score_label.text = str(loser_score)


func _on_confirm_button_pressed():
	if MatchSettings.is_online_game:
		NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
