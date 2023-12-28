extends Context_Mode
class_name Deploy_Mode

var tray = null
var tray_spawns = null
var tray_units = null

var deployable_units : Array = []
var completed_units : Array = []

var spaces_taken : Array = []
var spaces_freed : Array = []

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	tray = grid_manager.get_node("Deployment_Tray")
	tray_spawns = tray.get_node("Tray_Spawn_Locations").get_children()
	tray_units = tray.get_node("Units_Container")
	
	deployable_units = client_manager.match_state.player_data[client_manager.local_player_index].deployment_tray.duplicate(true)
	refresh_tray()
	
	ui_manager.enable_cancel_confirm_buttons(0, 0)
	ui_manager.disable_confirm_button(true)

func refresh_tray():
	# Clear all units out of tray
	for unit in tray_units.get_children():
		unit.queue_free()
	
	# Check if deployment is complete - if so, reveal Confirm button
	if deployable_units.size() < 1:
		ui_manager.disable_confirm_button(false)
	else:
		ui_manager.disable_confirm_button(true)
	
	# Count the number of units created in tray, to avoid going out of bounds
	var unit_increment = 0
	for unit in deployable_units:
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
		
		
		unit_increment += 1 
		
		

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	return true

func pressed_confirm() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	# Return all units to the deployment tray
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	return true

func toggle_grid() -> bool:
	return true

func cleanup():
	ui_manager.disable_cancel_confirm_buttons()
