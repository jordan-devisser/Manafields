extends Context_Mode
class_name Deploy_Mode

var tray_prefab = preload("res://prefabs/systems/grid_manager/deployment_tray.tscn")

var tray = null
var tray_spawns = null
var tray_units = null

var deployable_units : Array = []
var completed_units : Array = []
var spaces_taken : Array = []
var submittable_deployments : Array = [] # Array of Dicts, schema { 'unit': Unit, 'new_pos': Vector2 }

var grid_was_visible : bool = false

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Place each of your units on the board, within your territory, then press Confirm.")
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# Get references to deploy tray Nodes
	tray = tray_prefab.instantiate()
	grid_manager.add_child(tray)
	tray_spawns = tray.get_node("Tray_Spawn_Locations").get_children()
	tray_units = tray.get_node("Units_Container")
	
	# Make the tray visible in case it has been hidden
	tray.visible = true
	
	# Load units in from match state, and refresh the tray
	deployable_units = client_manager.match_state.player_data[client_manager.local_player_index].deployment_tray.duplicate(true)
	refresh_tray()
	
	# Show Confirm / Cancel, but grey out Confirm (enable it later when deployment is complete)
	ui_manager.enable_cancel_confirm_buttons(0, 0)
	ui_manager.disable_confirm_button(true)

func _process(delta):
	if MatchSettings.is_online_game:
		if client_manager.match_state.player_data[client_manager.local_player_index].can_deploy == false:
			client_manager.destroy_context_mode(true)

func clear_unit_tray():
	# Clear all units out of tray
	for unit in tray_units.get_children():
		unit.queue_free()

func deployment_is_complete():
	var deployment_complete = true
	for entry in deployable_units:
		if entry is Unit:
			deployment_complete = false
			break
	
	return deployment_complete

func refresh_tray():
	# Destroy all unit prefabs in tray
	clear_unit_tray()
	
	# Check if deployment is complete - if so, reveal Confirm button
	var deployment_complete = deployment_is_complete()
	
	if deployment_complete:
		ui_manager.disable_confirm_button(false)
	else:
		ui_manager.disable_confirm_button(true)
	
	# Count the number of units created in tray, to avoid going out of bounds
	var unit_increment = 0
	for unit in deployable_units:
		# Skip null entries, but increment the counter anyway
		if unit == null:
			unit_increment += 1
			continue
		
		# If the number of units already spawned in tray is equal to the number of available spawns, break out of this loop
		if unit_increment + 1 == tray_spawns.size():
			break
		
		# Ask the Grid Manager to create the unit (this method returns the unit, will need to adjust its position afterwards)
		var prefab = grid_manager.create_unit_from_data(unit, Vector2(0,0))
		
		# Reparent the node (by default, it gets created in the normal units container)
		prefab.reparent(tray_units)
		
		# Get the next available tray spawn (not taken) - use the size of array holding units that are yet to be deployed
		var spawn_pos = tray_spawns[unit_increment].position
		prefab.position = spawn_pos
		prefab.snap_pos = spawn_pos
		prefab.set_animation_player(false)
		
		unit_increment += 1 

func draw_units_to_board():
	# Ask grid manager to clean up all units on board
	grid_manager.destroy_all_units(false)

	# Manually y-sort submittable deployments before units are instantiated
	submittable_deployments.sort_custom(func(a,b): return a.position.y < b.position.y)
	
	# Iterate over submittable_deployments, and ask grid manager to create a unit for each
	for submission in submittable_deployments:
		var unit_data : Unit = submission['unit']
		var pos : Vector2 = submission['new_pos']
		
		grid_manager.create_unit_from_data(unit_data, pos)

func return_unit_to_tray(unit_data : Unit):
	# Capture the deployed coordinates from the submittable entry
	var submittable_entry = null
	var coords = null
	for entry in submittable_deployments:
		if entry['unit'].instance_id == unit_data.instance_id:
			submittable_entry = entry
			coords = entry['new_pos']
			break
	
	# Erase the submittable entry for that unit
	submittable_deployments.erase(submittable_entry)
	
	# If the unit is still in deployable_units:
	if unit_data not in deployable_units:
		# Add the unit_data object back into deployable_units
		deployable_units.append(unit_data)
	
	# If the unit is in completed_units:
	if unit_data in completed_units:
		# Remove the unit_data object from completed_units
		completed_units.erase(unit_data)
	
	# Remove the deployed coords from spaces_taken
	spaces_taken.erase(coords)
	
	# Clear the unit selection on client_manager
	client_manager.clear_selection()
	
	# Call draw_units_to_board
	draw_units_to_board()
	
	# Call refresh_tray
	refresh_tray()

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Confirm that the unit exists in the tray or on the board
	if unit_data not in deployable_units && unit_data not in completed_units:
		assert(false, "ERROR - Attempted to select a unit during deployment, but the unit was neither in the tray nor on the board!")
		return true
	
	# Set the selection with client_manager
	client_manager.set_selected_unit(unit_data)
	
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Clear unit selection
	client_manager.clear_selection()
	
	return true

func pressed_confirm() -> bool:
	# Confirm that there are no longer any deployable units
	if deployment_is_complete() == false:
		return true
	
	# Confirm that submittable_deployments length equals player's deployment tray length
	if submittable_deployments.size() != client_manager.match_state.player_data[client_manager.local_player_index].deployment_tray.size():
		return true
	
	# Submit the submittable_deployments array to client_manager
	client_manager.submit_action_deployment(submittable_deployments)
	
	return true

func pressed_cancel() -> bool:
	# Ask grid manager to destroy all units created on board
	grid_manager.destroy_all_units(false)
	
	# Set deployable_units to empty
	deployable_units = []
	
	# Set completed units to empty
	completed_units = []
	
	# Set submittable_deployments to empty
	submittable_deployments = []
	
	# Set spaces taken to empty
	spaces_taken = []
	
	# Assign a copy of the player's deployment_tray in match state to deployable_units
	deployable_units = client_manager.match_state.player_data[client_manager.local_player_index].deployment_tray.duplicate(true)
	
	# Refresh the tray
	refresh_tray()
	
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	# Ensure that a selected unit even exists
	if client_manager.selected_unit == null:
		return false
	
	# Ensure that the unit is the selected unit
	if unit_data.instance_id != client_manager.selected_unit.instance_id:
		return false
	
	# Ensure that the mouse is within the grid
	if !grid_manager.is_within_grid(grid_manager.grid_xy_from_mouse()):
		return false
	
	return true

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# Ensure that the drop coords are within the grid bounds
	var within_grid = grid_manager.is_within_grid(coords)
	if not within_grid:
		return true
	
	# Ensure that the drop coords are within the player's DZ
	var within_dz = coords in client_manager.match_state.scenario.player_deployment_squares[client_manager.local_player_index]
	if not within_dz:
		print("Unit returned to tray - not within DZ! Square was: " + str(coords))
		# RETURN UNIT TO TRAY!
		return_unit_to_tray(unit_data)
		return true
	
	# Ensure that the drop coords do not contain terrain
	var no_terrain = client_manager.match_state.grid_array[coords.x][coords.y] not in ["BT", "OT"]
	if not no_terrain:
		return true
	
	# Ensure that the drop coords are not in spaces_taken
	var space_free = coords not in spaces_taken
	if not space_free:
		return true
	
	# DEPLOYMENT IS VALIDATED!
	
	# If the unit is from the tray, destroy the tray prefab, create a new one, and update submittable_moves
	if unit_data in deployable_units && unit_data not in completed_units:
		# Destroy the unit prefab from the tray
		var prefab = null
		for unit in tray_units.get_children():
			if unit.unit_data.instance_id == unit_data.instance_id:
				prefab = unit
				break
		
		prefab.queue_free()
		
		# IF the number of deployable_units - 1 is equal to or smaller than the number of spawn locations,
		# grab the index number of this unit in deployable_units, and replace that element with a null value,
		# in order to keep units in position on the tray.
		var index = null
		if deployable_units.size() + 1 <= tray_spawns.size():
			index = deployable_units.find(unit_data)
			
		# Move the unit_data object from deployable_units to completed_units
		deployable_units.erase(unit_data)
		completed_units.append(unit_data)
		
		# If the index is not null, insert a null value into deployable units
		if index != null:
			deployable_units.insert(index, null)
		
		# Create a submittable_deployments entry
		submittable_deployments.append({
			'unit': unit_data,
			'new_pos': coords
		})
		
		# Add the coords to spaces_taken
		spaces_taken.append(coords)
		
		# Ask Grid Manager to cleanup units from board, then iterate over submittable_deployments and redraw them
		draw_units_to_board()
	
	# ELIF THE UNIT HAS ALREADY BEEN DEPLOYED
		# Access unit's origin by looking it up in submittable_deployments
		# Remove origin from spaces_taken
		# Add new coords to spaces_taken
		# Set new_pos in submittable_deployment to these new coords
		# Call self.draw_units_to_board() to refresh
	
	# If the unit was already on the board, allow them to change their position, and update all values accordingly
	elif unit_data in completed_units && unit_data not in deployable_units:
		# First, get the unit's origin by fetching their submittable_deployments entry (and also removing it)
		var submittable_entry = null
		var origin = null
		for deployment in submittable_deployments:
			if deployment['unit'].instance_id == unit_data.instance_id:
				submittable_entry = deployment
				origin = deployment['new_pos']
		
		submittable_deployments.erase(submittable_entry)
		
		# Remove the origin from spaces_taken, and add the new coords
		spaces_taken.erase(origin)
		spaces_taken.append(coords)
		
		# Create a new submittable_deployments entry
		submittable_deployments.append({
			'unit': unit_data,
			'new_pos': coords
		})
		
		# Ask Grid Manager to redraw all units
		draw_units_to_board()
	
	# THEN: CLEAR UNIT SELECTION WITH CLIENT_MANAGER
	client_manager.clear_selection()
	
	# THEN: CALL SELF.REFRESH_TRAY()
	refresh_tray()
	
	return true

func toggle_grid() -> bool:
	# No behaviour - force grid on during deployment!
	return true

func cleanup():
	# Set grid visibility toggle back to user default prior to move context
	if self.grid_was_visible:
		grid_manager.show_grid()
	else:
		grid_manager.hide_grid()
	
	# Cleanup all units on the board
	#grid_manager.destroy_all_units(false)
	
	# Hide the deployment tray
	tray.queue_free()
	
	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
