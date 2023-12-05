extends CanvasLayer

var army_selection_0 = "humans"
var army_selection_1 = "humans"

@onready var select_0 = $Faction_Select_0
@onready var select_1 = $Faction_Select_1

@onready var begin_button = $Button

func _on_faction_select_0_item_selected(index):
	print("VALUE: " + str(index))
	if index == 0:
		army_selection_0 = "humans"
	
	elif index == 1:
		army_selection_0 = "elves"
	
	elif index == 2:
		army_selection_0 = "orcs"

	elif index == 3:
		army_selection_0 = "undead"

func _on_faction_select_1_item_selected(index):
	print("VALUE: " + str(index))
	if index == 0:
		army_selection_1 = "humans"
	
	elif index == 1:
		army_selection_1 = "elves"
	
	elif index == 2:
		army_selection_1 = "orcs"

	elif index == 3:
		army_selection_1 = "undead"

func _on_button_pressed():
	DebugArmySelections.player_0 = army_selection_0
	DebugArmySelections.player_1 = army_selection_1
	get_tree().change_scene_to_file("res://levels/default_level.tscn")


func _on_check_button_toggled(button_pressed):
	DebugArmySelections.automate_deployment = button_pressed
