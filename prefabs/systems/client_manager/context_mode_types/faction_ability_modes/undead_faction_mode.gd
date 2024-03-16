extends Context_Mode
class_name Undead_Faction_Mode

var eligible_units = []
var selected_units = []

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

	ui_manager.set_tooltip_constant("Select 3 Zombie units to destroy, dealing 3 Damage to all adjacent units.")

	var highlight_squares = []

	for prefab in grid_manager.units_container.get_children():
		if prefab.unit_data.player_index == client_manager.match_state.active_player:
			if prefab.unit_data is Zombie_Unit:
				eligible_units.append(prefab.unit_data)
				highlight_squares.append(prefab.unit_data.grid_xy)

	grid_manager.highlight_healing_squares(highlight_squares)
	ui_manager.enable_cancel_confirm_buttons(0, 5)
	ui_manager.disable_confirm_button(true)

func get_context_name() -> String:
	return "Undead_Faction_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	if unit_data in eligible_units && unit_data not in selected_units && selected_units.size() < 3:
		selected_units.append(unit_data)
		ui_manager.disable_confirm_button(false)

		# Make Unit Prefab into a Ghost and move to new position
		grid_manager.draw_unit_as_ghost(unit_data, unit_data.grid_xy)
		# THIS IS NAUGHTY
		client_manager.server_facade.submit_ghost_event(unit_data.instance_id, coords)

		# Allow context to continue
		return true
	
	# Ignore
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Abort context
	return false

func pressed_confirm() -> bool:
	if selected_units.size() > 0:
		client_manager.submit_action_undead_ability(selected_units)
	return true

func pressed_cancel() -> bool:
	# Abort context
	return false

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
	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
	
	grid_manager.redraw_all_units(false)
	# THIS IS NAUGHTY
	client_manager.server_facade.submit_cancel_ghost_event()
