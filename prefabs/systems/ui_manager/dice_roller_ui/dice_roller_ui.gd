extends Node2D

@onready var dice_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_prefab.tscn")
@onready var dice_spawns = get_node("Dice_Container").get_node("Dice_Spawn_Locations")
@onready var dice_instances = get_node("Dice_Container").get_node("Dice_Instances")

@onready var dice_num_label = get_node("DEBUG_Dice_Num_Label")

# check the value of this state whenever user drops dice into portal
enum States {READY, ROLL_PRIORITY, PRIORITY_RESULT, ROLL_TO_HIT, REMOVE_HIT_FAILURES, ROLL_TO_BREAK, REMOVE_BREAK_FAILURES, COMBAT_RESULT}
var state = States.READY

var num_dice_total : int = 0
var num_dice_spawned : int = 0

var roll_results = []

var mouse_in_container : bool = false
var dice_following : bool = false
@onready var last_mouse_position : Vector2 = get_global_mouse_position()

func _process(delta):
	# DEBUG - CALL PRIORITY ROLL STRAIGHT AWAY FOR TESTING
	if num_dice_total == 0 && num_dice_spawned == 0:
		perform_priority_roll(5, 2)

func _physics_process(delta):
	process_dice_follow(delta)

func process_dice_follow(delta):
	if Input.is_action_just_pressed("click") && mouse_in_container:
		dice_following = true
	elif Input.is_action_just_released("click") || !mouse_in_container:
		dice_following = false
	
	if dice_following:
		for dice in dice_instances.get_children():
			dice.global_position = lerp(dice.global_position, get_global_mouse_position(), 25 * delta)
	elif !dice_following:
		# TO-DO: CHECK FOR DROP INTO PORTAL
		for dice in dice_instances.get_children():
			dice.global_position = lerp(dice.global_position, dice.snap_position, 25 * delta)
	
	last_mouse_position = get_global_mouse_position()
	

func perform_priority_roll(local_result : int, opponent_result : int):
	state = States.ROLL_PRIORITY
	num_dice_total = 15
	roll_results.append(local_result)
	update_dice_num_label()

func update_dice_num_label():
	dice_num_label.text = str(num_dice_total - num_dice_spawned)

func create_dice_any_face():
	var roll = RandomNumberGenerator.new().randi_range(1, 6)
	var dice = dice_prefab.instantiate()
	dice_instances.add_child(dice)
	dice.inject_dice_roller_ui(self)
	dice.set_face_value(roll, false)
	return dice

func create_dice_vs_target(target : int, is_fail : bool):
	var dice = dice_prefab.instantiate()
	dice_instances.add_child(dice)
	dice.inject_dice_roller_ui(self)
	
	if is_fail:
		var roll = RandomNumberGenerator.new().randi_range(1, target - 1)
		dice.set_face_value(roll, true)
	else:
		var roll = RandomNumberGenerator.new().randi_range(target, 6)
		dice.set_face_value(roll, false)
	
	return dice
	
func get_random_spawn():
	var searching = true
	
	# randomly select a dice spawn, check if it is empty, if so, return it
	while (searching):
		var random_spawn_index = RandomNumberGenerator.new().randi_range(0, dice_spawns.get_children().size() - 1)
		var random_spawn_location = dice_spawns.get_children()[random_spawn_index].position
		
		var taken = false
		
		for existing_dice in dice_instances.get_children():
			if existing_dice.position == random_spawn_location:
				taken = true
		
		if taken == false:
			searching = false
			return random_spawn_location

func _on_dice_bag_input_event(viewport, event, shape_idx):
	if (event is InputEventMouseButton && event.is_action_pressed("click")):
		if num_dice_spawned == 0 && num_dice_total == 0:
			# abort if user attempts to generate dice before roll details are initialised
			return
		
		if num_dice_spawned < num_dice_total:
			var dice = create_dice_any_face()
			dice.set_snap_position(get_random_spawn())
			num_dice_spawned += 1
			update_dice_num_label()

func _on_dice_container_mouse_entered():
	mouse_in_container = true

func _on_dice_container_mouse_exited():
	mouse_in_container = false
