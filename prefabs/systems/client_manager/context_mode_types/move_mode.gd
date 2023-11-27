extends Context_Mode
class_name Move_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

func unit_clicked(unit_data : Unit, coords : Vector2):
	# When this context mode is created, a unit selection implicitly exists on Client_Manager.
	# Therefore, if another unit is clicked and this method is called, return FALSE to indicate
	# to the Client_Manager that this context mode should be cleaned up and destroyed.
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	var square_is_legal = coords in grid_manager.get_legal_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true)
	if square_is_legal:
		# do not allow a player to "Move" onto the same space
		if unit_data.grid_xy != coords:
			client_manager.submit_action_move_unit(unit_data, coords)
	else:
		print("MOVE_MODE: DEBUG - Attempted to move unit onto illegal square!")
	
	return true

func cleanup():
	pass
