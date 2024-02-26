extends Control
class_name New_Dice_Roller_UI

@onready var SUCCESS_TEXTURE = {
	1: preload("res://art/dice_roller/dice_normal/dice face 1.png"),
	2: preload("res://art/dice_roller/dice_normal/dice face 2.png"),
	3: preload("res://art/dice_roller/dice_normal/dice face 3.png"),
	4: preload("res://art/dice_roller/dice_normal/dice face 4.png"),
	5: preload("res://art/dice_roller/dice_normal/dice face 5.png"),
	6: preload("res://art/dice_roller/dice_normal/dice face 6.png")
}

@onready var FAIL_TEXTURE = {
	1: preload("res://art/dice_roller/dice_red/dice red face 1.png"),
	2: preload("res://art/dice_roller/dice_red/dice red face 2.png"),
	3: preload("res://art/dice_roller/dice_red/dice red face 3.png"),
	4: preload("res://art/dice_roller/dice_red/dice red face 4.png"),
	5: preload("res://art/dice_roller/dice_red/dice red face 5.png"),
	6: preload("res://art/dice_roller/dice_red/dice red face 6.png")
}

@onready var STEP_TABS = {
	"step_1": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_1_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_1_Tab/Expanded_Label,
	},
	"step_2": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_2_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_2_Tab/Expanded_Label,
	},
	"step_3": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_3_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_3_Tab/Expanded_Label,
	},
	"step_4": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_4_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_4_Tab/Expanded_Label,
	},
	"step_5": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_5_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_5_Tab/Expanded_Label,
	}
}

@onready var DICE_ROWS = {
	"face_1": {
		"delete_button": $Dice_Container/Delete_1_Button,
		"success_spawns": $Dice_Container/Delete_1_Button/Face_1_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_1_Button/Face_1_Fail_Spawns,
	},
	"face_2": {
		"delete_button": $Dice_Container/Delete_2_Button,
		"success_spawns": $Dice_Container/Delete_2_Button/Face_2_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_2_Button/Face_2_Fail_Spawns,
	},
	"face_3": {
		"delete_button": $Dice_Container/Delete_3_Button,
		"success_spawns": $Dice_Container/Delete_3_Button/Face_3_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_3_Button/Face_3_Fail_Spawns,
	},
	"face_4": {
		"delete_button": $Dice_Container/Delete_4_Button,
		"success_spawns": $Dice_Container/Delete_4_Button/Face_4_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_4_Button/Face_4_Fail_Spawns,
	},
	"face_5": {
		"delete_button": $Dice_Container/Delete_5_Button,
		"success_spawns": $Dice_Container/Delete_5_Button/Face_5_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_5_Button/Face_5_Fail_Spawns,
	},
	"face_6": {
		"delete_button": $Dice_Container/Delete_6_Button,
		"success_spawns": $Dice_Container/Delete_6_Button/Face_6_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_6_Button/Face_6_Fail_Spawns,
	}
}

@onready var roll_to_hit_button = $Roll_To_Hit_Button
@onready var roll_to_break_button = $Roll_To_Break_Button
@onready var continue_button = $Continue_Button

var data : Pending_Combat_Data = null
var attacker : Unit = null
var target : Unit = null

enum Phase { NONE, ROLL_TO_HIT, REMOVE_HIT_FAILS, ROLL_TO_BREAK, REMOVE_BREAK_FAILS, FINAL_RESULTS }
var phase : Phase = Phase.NONE

var roll_to_hit_setup_complete : bool = false
var remove_hit_fails_setup_complete : bool = false
var roll_to_break_setup_complete : bool = false
var remove_break_fails_setup_complete : bool = false
var final_results_setup_complete : bool = false

func init_roll(data : Pending_Combat_Data, attacker_unit_data : Unit, target_unit_data : Unit):
	self.data = data
	self.attacker = attacker_unit_data
	self.target = target_unit_data

	init_unit_panels()
	clear_all_dice()

	# After initialisation, kick off the state machine
	phase = Phase.ROLL_TO_HIT

func _process(delta):
	# Do not process the state machine until roll details are initialised
	if phase == Phase.NONE:
		return
	
	# Process finite state
	elif phase == Phase.ROLL_TO_HIT:
		process_roll_to_hit()
	elif phase == Phase.REMOVE_HIT_FAILS:
		process_remove_hit_fails()
	elif phase == Phase.ROLL_TO_BREAK:
		process_roll_to_break()
	elif phase == Phase.REMOVE_BREAK_FAILS:
		process_remove_break_fails()
	elif phase == Phase.FINAL_RESULTS:
		process_final_results()


func init_unit_panels():
	# Set the sprites for the units
	# Set the HP values for the units

	# Attacker: 
	#	Set the To Hit value (show as green if buff_to_hit == true)
	#	Set the Damage value (show as green if advantage vs target)

	# Target:
	#	Set the Armour value (show as green if buff_to_armour == true)
	pass

func clear_all_dice():
	pass