extends Context_Mode
class_name Fight_Mode

var combat_summary_prefab = preload("res://prefabs/ui_prefabs/combat_summary.tscn")
var summary = null

var selected_unit : Unit = null
var fight_squares : Array = [] # Array of Vector2

var target_unit : Unit = null

var grid_was_visible : bool = false

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Click to target an enemy unit in melee.")
	
	self.selected_unit = client_manager.selected_unit
	self.fight_squares = get_fight_squares(selected_unit)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# Show a Cancel button before target is selected
	ui_manager.enable_cancel_confirm_buttons(client_manager.evaluate_fight_cost(client_manager.selected_unit), 0)
	ui_manager.disable_confirm_button(true)
	
	# Highlight fight squares
	grid_manager.highlight_combat_squares(self.fight_squares)

func get_fight_squares(unit : Unit):
	var x = unit.grid_xy.x
	var y = unit.grid_xy.y
	
	var fight_squares = []
	
	if client_manager.evaluate_can_fight_diagonally(unit):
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
	if unit_data.instance_id == selected_unit.instance_id:
		# Abort this context if player clicks on the fighting unit
		return false
	
	if !unit_data.grid_xy in self.fight_squares:
		# Player attempted to target a unit out of range, abort this context
		return false
	
	if unit_data.player_index == selected_unit.player_index:
		# Player attempted to target a friendly unit, abort this context
		return false
	
	# Set the selected target
	target_unit = unit_data
	
	# Clear the combat summary if one already exists
	if self.summary != null:
		self.summary.queue_free()
	
	# Create the combat summary to show average damage, and reveal Confirm/Cancel buttons
	self.summary = combat_summary_prefab.instantiate()
	ui_manager.add_combat_summary(self.summary)
	
	# Calculate data for combat summary
	var order_cost = client_manager.evaluate_fight_cost(self.selected_unit)
	var attacker = self.selected_unit
	var target = self.target_unit
	var num_dice = client_manager.get_num_attacks(self.selected_unit)
	var to_hit_target = client_manager.get_melee_to_hit_target(self.selected_unit)
	var num_auto_hits = client_manager.get_num_auto_hits(self.selected_unit, "Fight Order")
	var num_auto_breaks = client_manager.get_num_auto_breaks(self.selected_unit)
	var to_break_target = client_manager.get_to_break_target(self.target_unit)
	var damage = client_manager.get_melee_damage(self.selected_unit, self.target_unit)
	
	self.summary.init_summary("Fight Order", order_cost, attacker, target, num_dice, to_hit_target, num_auto_hits, to_break_target, num_auto_breaks, damage)
	self.summary.connect("pressed_cancel", Callable(client_manager, "_on_event_bus_cancel_button_pressed"))
	self.summary.connect("pressed_confirm", Callable(client_manager, "_on_event_bus_confirm_button_pressed"))
	
	return true
	
func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Ignore empty square clicks in positions that are valid fight squares
	if !(grid_xy in self.fight_squares):
		# Flagging false indicates that this context should be destroyed
		return false
	
	return true

func pressed_confirm() -> bool:
	if target_unit == null:
		return true

	print("Fight_Mode: Submitted action fight to client manager.")
	client_manager.submit_action_fight(client_manager.selected_unit, target_unit)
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
