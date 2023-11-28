extends Context_Mode
class_name Fight_Mode

var selected_unit : Unit = null
var fight_squares : Array = [] # Array of Vector2

var target_unit : Unit = null

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	self.selected_unit = client_manager.selected_unit
	self.fight_squares = get_fight_squares(selected_unit)
	
	# Highlight fight squares
	grid_manager.highlight_combat_squares(self.fight_squares)

func get_fight_squares(unit : Unit):
	var x = unit.grid_xy.x
	var y = unit.grid_xy.y
	
	var fight_squares = []
	
	if unit is Infantry_Unit:
		var northwest = Vector2(x - 1, y - 1)
		var north = Vector2(x, y - 1)
		var northeast = Vector2(x + 1, y - 1)
		var east = Vector2(x + 1, y)
		var southeast = Vector2(x + 1, y + 1)
		var south = Vector2(x, y + 1)
		var southwest = Vector2(x - 1, y + 1)
		var west = Vector2(x - 1, y)
		
		fight_squares = [northwest, north, northeast, east, southeast, south, southwest, west]
	else:
		var north = Vector2(x, y - 1)
		var east = Vector2(x + 1, y)
		var south = Vector2(x, y + 1)
		var west = Vector2(x - 1, y)
		
		fight_squares = [north, south, east, west]
	
	var squares_to_remove = []

	for square in fight_squares:
		if !grid_manager.is_within_grid(square):
			squares_to_remove.append(square)
			break

		if client_manager.match_state.grid_array[square.x][square.y] is Unit:
			if client_manager.match_state.grid_array[square.x][square.y].player_index == unit.player_index:
				squares_to_remove.append(square)
		elif client_manager.match_state.grid_array[square.x][square.y] in ["BT", "OT"]:
			squares_to_remove.append(square)
	
	# Remove non-valid squares (bug previously when performing this inside previous loop)
	for square in squares_to_remove:
		fight_squares.erase(square)
	
	return fight_squares

func get_context_name() -> String:
	return "Fight_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	return true
	if unit_data.instance_id == selected_unit.instance_id:
		# Abort this context if player clicks on their own unit
		return false
	
func empty_square_clicked(grid_xy : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_confirm() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func cleanup():
	assert(false, "ERROR - You have not implemented this method yet!")
