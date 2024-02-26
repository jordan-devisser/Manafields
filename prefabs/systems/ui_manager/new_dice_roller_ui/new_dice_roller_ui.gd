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

@onready var delete_1_button = $Dice_Container/Delete_1_Button
@onready var face_1_successes = $Dice_Container/Delete_1_Button/Face_1_Success_Spawns
@onready var face_1_fails = $Dice_Container/Delete_1_Button/Face_1_Fail_Spawns

@onready var delete_2_button = $Dice_Container/Delete_2_Button
@onready var face_2_successes = $Dice_Container/Delete_2_Button/Face_2_Success_Spawns
@onready var face_2_fails = $Dice_Container/Delete_2_Button/Face_2_Fail_Spawns

@onready var delete_3_button = $Dice_Container/Delete_3_Button
@onready var face_3_successes = $Dice_Container/Delete_3_Button/Face_3_Success_Spawns
@onready var face_3_fails = $Dice_Container/Delete_3_Button/Face_3_Fail_Spawns

@onready var delete_4_button = $Dice_Container/Delete_4_Button
@onready var face_4_successes = $Dice_Container/Delete_4_Button/Face_4_Success_Spawns
@onready var face_4_fails = $Dice_Container/Delete_4_Button/Face_4_Fail_Spawns

@onready var delete_5_button = $Dice_Container/Delete_5_Button
@onready var face_5_successes = $Dice_Container/Delete_5_Button/Face_5_Success_Spawns
@onready var face_5_fails = $Dice_Container/Delete_5_Button/Face_5_Fail_Spawns

@onready var delete_6_button = $Dice_Container/Delete_6_Button
@onready var face_6_successes = $Dice_Container/Delete_6_Button/Face_6_Success_Spawns
@onready var face_6_fails = $Dice_Container/Delete_6_Button/Face_6_Fail_Spawns

@onready var roll_to_hit_button = $Roll_To_Hit_Button
@onready var roll_to_break_button = $Roll_To_Break_Button
@onready var continue_button = $Continue_Button
