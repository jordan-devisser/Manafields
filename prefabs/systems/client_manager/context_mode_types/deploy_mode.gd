extends Context_Mode
class_name Deploy_Mode

var army_tray_prefab = preload("res://prefabs/systems/grid_manager/army_tray.tscn")
var unit_prefab = preload("res://prefabs/units/unit_prefab.tscn")

var army_tray = null
var spawn_locations = null
var units_container = null
var mouse_area = null

var units_in_tray : Array = []
var units_on_board : Array = []

var legal_squares : Array = []
var spaces_taken : Array = []
var submittable_deployments = [] # schema { 'unit': Unit, 'pos': Vector2 }

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	army_tray = army_tray_prefab.instantiate()
	grid_manager.add_child(army_tray)
	
	spawn_locations = army_tray.get_node("Spawn_Locations")
	units_container = army_tray.get_node("Units_Container")
	mouse_area = army_tray.get_node("Mouse_Area")
	
	refresh_legal_squares()
	get_deployable_units()
	refresh_tray()
	
	ui_manager.enable_cancel_confirm_buttons()
	
	# spawn deployment tray prefab (via the grid manager)
	# populate with units
	# register listeners for mouse click&hold on the tray controls to slide it L/R

func refresh_tray():
	for prefab in units_container.get_children():
		prefab.queue_free()
	
	var spawn_positions = []
	for spawn in spawn_locations.get_children():
		spawn_positions.append(spawn.position)
	
	var i = 0
	for unit in units_in_tray:
		var new_unit = unit_prefab.instantiate()
		units_container.add_child(new_unit)
		new_unit.init_unit(unit)
		new_unit.position = spawn_positions[i]
		
		new_unit.set_animation_player(false)
		i += 1
		

func get_deployable_units():
	var player_index = client_manager.local_player_index
	units_in_tray = client_manager.match_state.player_data[player_index].deployment_tray

func refresh_legal_squares():
	var player_index = client_manager.local_player_index
	var all_squares = client_manager.match_state.scenario.player_deployment_squares[player_index]
	
	legal_squares = []
	
	for square in all_squares:
		if client_manager.match_state.grid_array[square.x][square.y] in ["BT", "OT"]:
			continue
		
		if square in spaces_taken:
			continue
		
		legal_squares.append(square)

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# If the unit is in the deployment tray, or in the deployment zone, select them.
	if unit_data in units_in_tray || unit_data in units_on_board:
		client_manager.set_selected_unit(unit_data)
	
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	client_manager.clear_selection()
	return true

func pressed_confirm() -> bool:
	# If the player's deployment tray is empty, submit the deployment
	
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	# Return all units to the deployment tray
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	# If the unit is the selected unit, continue
	
	# If the unit is in the deployment zone, or on the tray, return true
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# If the unit was deployed and the drop position is on the tray, return them to tray and free up position
	
	# Else if unit was on tray and was dropped in DZ, record their deploy pos and remove them from tray units pending
	# Remember to check all taken squares (none of which will be in the grid array)
	
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func toggle_grid() -> bool:
	# No behaviour
	return true

func cleanup():
	# Set grid visibility toggle back to user default prior to move context
	if self.grid_was_visible:
		grid_manager.show_grid()
	else:
		grid_manager.hide_grid()
	
	ui_manager.disable_cancel_confirm_buttons()
