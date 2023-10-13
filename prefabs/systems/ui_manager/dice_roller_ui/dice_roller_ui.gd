extends Node2D

@onready var dice_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_prefab.tscn")

var num_dice : int

func perform_priority_roll(local_result : int, opponent_result : int):
	num_dice = 1
	
	var dice = create_dice_any_face()
	
	# create 1 dice
	# randomise its spawn position
	# allow user to drag it to portal
	# pop it out with the result
	# ?? server shit
	# display both results, announce winner

func create_dice_any_face():
	var roll = RandomNumberGenerator.new().randi_range(1, 6)
	var dice = dice_prefab.instantiate()
	dice.set_face_value(roll, false)
	return dice

func create_dice_vs_target(target : int, is_fail : bool):
	var dice = dice_prefab.instantiate()
	
	if is_fail:
		var roll = RandomNumberGenerator.new().randi_range(1, target - 1)
		dice.set_face_value(roll, true)
	else:
		var roll = RandomNumberGenerator.new().randi_range(target, 6)
		dice.set_face_value(roll, false)
	
	return dice
	
	
