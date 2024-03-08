extends Context_Mode
class_name Humans_Faction_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Press Confirm to make all friendly Humans count as 3 units instead of 1 for control of objectives until your next turn.")
	
	var highlight_squares = []

	for prefab in grid_manager.units_container.get_children():
		if prefab.unit_data.player_index == client_manager.match_state.active_player:
			highlight_squares.append(prefab.unit_data.grid_xy)

	grid_manager.highlight_healing_squares(highlight_squares)
	ui_manager.enable_cancel_confirm_buttons(0, 5)

func get_context_name() -> String:
	return "Humans_Faction_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Abort context
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Abort context
	return false

func pressed_confirm() -> bool:
	client_manager.submit_action_humans_ability()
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
