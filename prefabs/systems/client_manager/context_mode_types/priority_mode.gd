extends Context_Mode
class_name Priority_Mode

var prio_ui_prefab = preload("res://prefabs/ui_prefabs/priority_roll_ui.tscn")
var prio_ui = null

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	prio_ui = prio_ui_prefab.instantiate()
	ui_manager.add_child(prio_ui)

func get_context_name() -> String:
	return "Priority_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# No behaviour
	return true

func pressed_confirm() -> bool:
	# First, determine whether the button is acting as a Roll button or a Begin Game button
	if prio_ui.prio_complete == false:
		client_manager.notify_roll_completed()
	else:
		# Button is now showing "Begin Game", so abort this context
		# But first, in hotseat mode, manually check for and switch hotseat mode
		if MatchSettings.is_hotseat_game && client_manager.local_player_index != client_manager.match_state.active_player:
			client_manager.DEBUG_rotate_hotseat_player()
		
		return false

	return true

func pressed_cancel() -> bool:
	# No behaviour (cancel button does not exist in this context)
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	# No behaviour
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour
	return true

func toggle_grid() -> bool:
	# No behaviour
	return true

func cleanup():
	print("CLEANED UP PRIO CONTEXT!")
	prio_ui.queue_free()
