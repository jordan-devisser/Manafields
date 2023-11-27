extends Context_Mode
class_name Move_Mode

var selected_unit : Unit = null
var legal_squares : Array = [] # Array of Vector2

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	self.selected_unit = client_manager.selected_unit
	self.legal_squares = grid_manager.get_legal_squares(selected_unit.player_index, selected_unit.speed, selected_unit.grid_xy, false, true)
	
	# Highlight legal move squares
	grid_manager.highlight_move_squares(selected_unit.player_index, selected_unit.speed, selected_unit.grid_xy, true, true)

func unit_clicked(unit_data : Unit, coords : Vector2):
	# When this context mode is created, a unit selection implicitly exists on Client_Manager.
	# - Therefore, if another unit is clicked and this method is called, return FALSE to indicate
	# to the Client_Manager that this context mode should be cleaned up and destroyed.
	# - However, if the same unit is clicked, return true and allow the context to remain.
	
	if unit_data.instance_id == client_manager.selected_unit.instance_id:
		return true
	else:
		return false

func empty_square_clicked(grid_xy : Vector2):
	# Ignore empty square clicks in positions that are legal moves
	if !(grid_xy in self.legal_squares):
		client_manager.destroy_context_mode()

func pressed_confirm():
	assert(false, "ERROR - You have not implemented this method yet!")

func pressed_cancel():
	assert(false, "ERROR - You have not implemented this method yet!")

func ok_to_drag(unit_data : Unit):
	assert(false, "ERROR - You have not implemented this method yet!")

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	# "snap" the unit back to origin pos while validating
	grid_manager.redraw_all_units()
	
	var square_is_legal = coords in self.legal_squares
	if square_is_legal:
		# do not allow a player to "Move" onto the same space
		if unit_data.grid_xy != coords:
			client_manager.submit_action_move_unit(unit_data, coords)
	else:
		print("MOVE_MODE: DEBUG - Attempted to move unit onto illegal square!")
	
	return true

func cleanup():
	grid_manager.remove_tile_highlights()
