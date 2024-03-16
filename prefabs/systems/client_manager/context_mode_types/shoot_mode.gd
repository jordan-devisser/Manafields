extends Context_Mode
class_name Shoot_Mode

var combat_summary_prefab = preload("res://prefabs/ui_prefabs/combat_summary.tscn")
var summary = null

var selected_unit : Unit = null
var shoot_squares : Array = [] # Array of Vector2

var target_unit : Unit = null

var grid_was_visible : bool = false

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Click to target an enemy unit from range.\n(Cannot shoot when adjacent to enemies. Cannot shoot Heroes that are adjacent to their Troops.)")
	
	self.selected_unit = client_manager.selected_unit
	self.shoot_squares = get_shoot_squares(selected_unit)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# Show a Cancel button before target is selected
	ui_manager.enable_cancel_confirm_buttons(client_manager.evaluate_shoot_cost(client_manager.selected_unit), 0)
	ui_manager.disable_confirm_button(true)
	
	# Highlight fight squares
	grid_manager.highlight_combat_squares(self.shoot_squares)

func get_shoot_squares(unit_data : Unit):
	if unit_data.shooting == null:
		assert(false, "ERROR - Attempted to highlight shooting squares for unit with no shooting profile!")
		client_manager.destroy_context_mode()
	
	# Uses the same BFS algo as movement squares, but includes a 'false' flag that does not allow units to block
	var shoot_squares = grid_manager.get_legal_squares(unit_data.player_index, unit_data.shooting.range, unit_data.grid_xy, true, false)
	
	var squares_to_remove = []

	# Remove highlights for squares that are illegal to target
	for square in shoot_squares:
		if !grid_manager.is_within_grid(square):
			# Remove squares that overflow the grid
			squares_to_remove.append(square)
			break

		if client_manager.match_state.grid_array[square.x][square.y] is Unit:
			if client_manager.match_state.grid_array[square.x][square.y].player_index == unit_data.player_index:
				# Remove friendly units from shoot squares
				squares_to_remove.append(square)
			elif client_manager.match_state.grid_array[square.x][square.y] is Hero_Unit:
				var unit = client_manager.match_state.grid_array[square.x][square.y]
				var adj_units = client_manager.get_adjacent_units(unit, false)
				
				var can_be_shot = true
				
				for adj in adj_units:
					if adj.player_index == unit.player_index && adj is Hero_Unit == false:
						can_be_shot = false
				
				if !can_be_shot:
					# Remove squares containing enemy Heroes that are adjacent to enemy troops
					squares_to_remove.append(square)
	
	# Remove all squares determined to be invalid / illegal
	for square in squares_to_remove:
		shoot_squares.erase(square)
	
	return shoot_squares

func get_context_name() -> String:
	return "Shoot_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	if unit_data.instance_id == selected_unit.instance_id:
		# Abort this context if player clicks on the shooting unit
		return false
	
	if !unit_data.grid_xy in self.shoot_squares:
		# Player attempted to target a unit out of range, abort this context
		return false
	
	if unit_data.player_index == selected_unit.player_index:
		# Player attempted to target a friendly unit, abort this context
		return false
	
	# TO-DO: SHOW CONFIRM BUTTON AND SUBMIT ACTION FROM THERE INSTEAD!
	
	target_unit = unit_data
	
	# Clear the combat summary if one already exists
	if self.summary != null:
		self.summary.queue_free()
	
	# Create the combat summary to show average damage, and reveal Confirm/Cancel buttons
	self.summary = combat_summary_prefab.instantiate()
	ui_manager.add_combat_summary(self.summary)
	
	# Calculate data for combat summary
	var order_cost = client_manager.evaluate_shoot_cost(self.selected_unit)
	var attacker = self.selected_unit
	var target = self.target_unit
	var num_dice = client_manager.get_num_attacks(self.selected_unit)
	var to_hit_target = client_manager.get_shooting_to_hit_target(self.selected_unit)
	var num_auto_hits = client_manager.get_num_auto_hits(self.selected_unit, "Shoot Order")
	var num_auto_breaks = client_manager.get_num_auto_breaks(self.selected_unit)
	var to_break_target = client_manager.get_to_break_target(self.target_unit)
	var damage = client_manager.get_shooting_damage(self.selected_unit, self.target_unit)
	
	self.summary.init_summary("Shoot Order", order_cost, attacker, target, num_dice, to_hit_target, num_auto_hits, to_break_target, num_auto_breaks, damage)
	self.summary.connect("pressed_cancel", Callable(client_manager, "_on_event_bus_cancel_button_pressed"))
	self.summary.connect("pressed_confirm", Callable(client_manager, "_on_event_bus_confirm_button_pressed"))
	
	return true
	
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Flag false to trigger destruction of this context
	return false

func pressed_confirm() -> bool:
	if target_unit == null:
		return true
	
	client_manager.submit_action_shoot(client_manager.selected_unit, target_unit)
	return false

func pressed_cancel() -> bool:
	# Abort context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	# NO BEHAVIOUR IN THIS CONTEXT, RETURN FALSE
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# NO BEHAVIOUR IN THIS CONTEXT, FLAG AS HANDLED
	return true

func toggle_grid() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func cleanup():
	# Set grid visibility toggle back to user default prior to move context
	if self.grid_was_visible:
		grid_manager.show_grid()
	else:
		grid_manager.hide_grid()
	
	# Destroy the combat summary
	if self.summary != null:
		self.summary.queue_free()
	
	ui_manager.disable_cancel_confirm_buttons()
	grid_manager.remove_tile_highlights()
