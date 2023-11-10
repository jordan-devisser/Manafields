extends Node2D

@onready var dice_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_prefab.tscn")
@onready var dice_spawns = get_node("Dice_Container").get_node("Dice_Spawn_Locations")
@onready var dice_instances = get_node("Dice_Container").get_node("Dice_Instances")

@onready var roll_info_label = get_node("DEBUG_Roll_Info_Label")

var ui_manager = null

# check the value of this state whenever user drops dice into portal
enum States {READY, ROLL_PRIORITY, PRIORITY_RESULT, ROLL_TO_HIT, REMOVE_HIT_FAILURES, ROLL_TO_BREAK, REMOVE_BREAK_FAILURES, COMBAT_RESULT}
var state = States.READY

var num_dice_spawned : int = 0
var roll_completed : bool = false

var priority_roll_results = []
var to_hit_roll_results = []
var to_break_roll_results = []
var total_damage = 0

var to_hit_target : int
var to_break_target : int

var mouse_in_container : bool = false
var dice_following : bool = false
var mouse_in_portal : bool = false

func _process(delta):
	update_label()

func _physics_process(delta):
	process_dice_follow(delta)

func process_dice_follow(delta):	
	if dice_following:
		for dice in dice_instances.get_children():
			dice.global_position = lerp(dice.global_position, get_global_mouse_position(), 25 * delta)

func process_roll_state_machine():
	if state == States.ROLL_PRIORITY:
		process_priority_roll()
	elif state == States.PRIORITY_RESULT:
		process_priority_result_state()
	elif state == States.ROLL_TO_HIT:
		process_to_hit_roll()
	elif state == States.REMOVE_HIT_FAILURES:
		process_remove_hit_failures()
	elif state == States.ROLL_TO_BREAK:
		process_to_break_roll()
	elif state == States.REMOVE_BREAK_FAILURES:
		process_remove_break_failures()
	elif state == States.COMBAT_RESULT:
		process_combat_result()

func update_label():
	if state == States.ROLL_PRIORITY:
		roll_info_label.text = "ROLL OFF FOR PRIORITY!"
	elif state == States.PRIORITY_RESULT:
		roll_info_label.text = ""
	elif state == States.ROLL_TO_HIT:
		roll_info_label.text = "ROLL TO HIT! (You need: " + str(to_hit_target) + "+)"
	elif state == States.REMOVE_HIT_FAILURES:
		roll_info_label.text = "CLICK TO REMOVE FAILURES. (You need: " + str(to_hit_target) + "+)"
	elif state == States.ROLL_TO_BREAK:
		roll_info_label.text = "ROLL TO BREAK! (You need: " + str(to_break_target) + "+)"
	elif state == States.REMOVE_BREAK_FAILURES:
		roll_info_label.text = "CLICK TO REMOVE FAILURES. (You need: " + str(to_break_target) + "+)"
	elif state == States.COMBAT_RESULT:
		roll_info_label.text = "RESULT: " + str(total_damage) + " DAMAGE."

func num_failures_remaining():
	var failures_remaining = 0
	for dice in dice_instances.get_children():
		if dice.is_fail:
			failures_remaining += 1
	return failures_remaining

func process_to_hit_roll():
	for result in to_hit_roll_results:
		var dice = create_dice_specific_face(result, !(result >= to_hit_target))
		dice.set_snap_position(get_random_spawn())
	
	# allow player to remove failures
	if num_failures_remaining() > 0:
		state = States.REMOVE_HIT_FAILURES
	else: # skip straight to rolling to break if no failures
		state = States.ROLL_TO_BREAK

func process_remove_hit_failures():
	pass

func process_to_break_roll():
	for result in to_break_roll_results:
		var dice = create_dice_specific_face(result, !(result >= to_break_target))
		dice.set_snap_position(get_random_spawn())
	
	# allow player to remove failures
	if num_failures_remaining() > 0:
		state = States.REMOVE_BREAK_FAILURES
	else: # skip straight to result if no failures
		state = States.COMBAT_RESULT
	roll_completed = true
	process_roll_state_machine()

func process_remove_break_failures():
	pass

func process_priority_roll():
	var dice = create_dice_specific_face(priority_roll_results[0], false)
	dice.set_snap_position(get_random_spawn())
	
	# roll has completed, set result state and call state machine again
	state = States.PRIORITY_RESULT
	roll_completed = true
	process_roll_state_machine()

func process_combat_result():
	pass

func process_priority_result_state():
	pass

func destroy_all_dice():
	for dice in dice_instances.get_children():
		dice.queue_free()
	num_dice_spawned = 0

func snap_dice_back_to_container():
	for dice in dice_instances.get_children():
			dice.global_position = dice.snap_position
	
func init_priority_roll(ui_manager, local_result : int):
	# inject ui_manager dependency at runtime
	self.ui_manager = ui_manager
	state = States.ROLL_PRIORITY
	generate_new_dice(1)
	priority_roll_results.append(local_result)

func init_combat_roll(ui_manager, to_hit_results : Array, to_hit_target : int, to_break_results : Array, to_break_target : int, total_damage : int):
	self.ui_manager = ui_manager
	
	state = States.ROLL_TO_HIT
	to_hit_roll_results = to_hit_results
	to_break_roll_results = to_break_results
	self.to_hit_target = to_hit_target
	self.to_break_target = to_break_target
	self.total_damage = total_damage
	
	generate_new_dice(to_hit_results.size())

func generate_new_dice(num : int):
	while num_dice_spawned < num:
		var dice = create_dice_any_face()
		dice.set_snap_position(get_random_spawn())
		num_dice_spawned += 1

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

func create_dice_specific_face(face : int, is_fail : bool):
	var dice = dice_prefab.instantiate()
	dice_instances.add_child(dice)
	dice.inject_dice_roller_ui(self)
	
	if is_fail:
		var roll = face
		dice.set_face_value(roll, true)
	else:
		var roll = face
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

func flip_failures_red():
	for dice in dice_instances.get_children():
		if dice.is_fail:
			dice.flip_red()

func _on_failure_dice_click(dice_prefab : Node2D):
	dice_prefab.queue_free()
	num_dice_spawned -= 1
	
	# check for one or fewer because the dice removed
	# in the line above is not actually removed until the
	# next frame...
	if num_failures_remaining() <= 1:
		if state == States.REMOVE_HIT_FAILURES:
			if to_break_roll_results.size() > 0:
				state = States.ROLL_TO_BREAK
			else:
				state = States.COMBAT_RESULT
		elif state == States.REMOVE_BREAK_FAILURES:
			state = States.COMBAT_RESULT

func _on_success_dice_click(dice_prefab : Node2D):
	if mouse_in_container && state not in [States.REMOVE_HIT_FAILURES, States.REMOVE_BREAK_FAILURES]:
		dice_following = true
	elif mouse_in_container:
		flip_failures_red()

func _on_success_dice_release(dice_prefab : Node2D):
	if !mouse_in_portal && dice_following:
		dice_following = false
		snap_dice_back_to_container()
	elif mouse_in_portal && dice_following && state not in [States.REMOVE_HIT_FAILURES, States.REMOVE_BREAK_FAILURES]:
		dice_following = false
		destroy_all_dice()
		# dice have been dropped in portal, process roll in context of state
		process_roll_state_machine()

func _on_dice_container_mouse_entered():
	mouse_in_container = true

func _on_dice_container_mouse_exited():
	mouse_in_container = false

func _on_dice_portal_mouse_entered():
	mouse_in_portal = true

func _on_dice_portal_mouse_exited():
	mouse_in_portal = false

func _on_outside_tray_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.is_pressed:
			# allow user to exit dice roller by clicking outside of tray
			if state in [States.PRIORITY_RESULT, States.COMBAT_RESULT]:
				if ui_manager != null:
					ui_manager.notify_dice_roller_completed()
				else:
					assert(false, "ERROR - UI_Manager not injected into Dice_Roller!") 
