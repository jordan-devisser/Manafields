extends Rolling_Mode
class_name Priority_Mode

var prio_ui_prefab = preload("res://prefabs/ui_prefabs/priority_roll_ui.tscn")

var prio_container = null
var confirm_button = null
var confirm_button_label = null

var p1_texture = null
var p1_dice_prefab = null

var p2_texture = null
var p2_dice_prefab = null

var prio_complete : bool = false

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	prio_container = prio_ui_prefab.instantiate()
	ui_manager.add_child(prio_container)
	
	prio_container = ui_manager.get_node("Priority_Slots_Container")
	confirm_button = prio_container.get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("Priority_Button")
	confirm_button_label = confirm_button.get_node("Priority_Button_Label")
	
	p1_texture = prio_container.get_node("HBoxContainer").get_node("P1_Frame").get_node("P1_Sprite_Texture")
	p1_dice_prefab = prio_container.get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("P1_Dice_Prefab")
	
	p2_texture = prio_container.get_node("HBoxContainer").get_node("P2_Frame").get_node("P2_Sprite_Texture")
	p2_dice_prefab = prio_container.get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("P2_Dice_Prefab")
	
	# 1) SET DEFAULT SETTINGS FOR PRIORITY
	
	# Show the priority container
	prio_container.visible = true
	
	# Hide both player's dice
	p1_dice_prefab.visible = false
	p2_dice_prefab.visible = false
	
	# Hide the confirm button
	confirm_button.visible = false
	confirm_button.disabled = true
	
	# Nullify player profile pictures
	p1_texture.texture = null
	p2_texture.texture = null
	
	# 2) INITIALISE THE UI FROM STATE
	initialise_priority_ui()

func initialise_priority_ui():
	var state : Match_State = client_manager.match_state
	var local_player : int = client_manager.local_player_index
	var opponent : int = 1 - local_player
	
	# 1) Fetch the profile pictures and set them
	var left_texture = ui_manager.get_node("Left_Margin_Container").get_node("Left_Player_Panel").get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture").texture
	var right_texture = ui_manager.get_node("Right_Margin_Container").get_node("Right_Player_Panel").get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture").texture
	
	p1_texture.texture = left_texture
	p2_texture.texture = right_texture
	
	# 2) Determine which players have completed their prio rolls
	var p1_rolled = !state.player_data[opponent].awaiting_prio
	var p2_rolled = !state.player_data[local_player].awaiting_prio
	
	# Set the face values of the dice
	p1_dice_prefab.set_face_value(state.player_data[opponent].prio_result, false)
	p2_dice_prefab.set_face_value(state.player_data[local_player].prio_result, false)
	
	# 3) If the local player has not rolled yet, set the text of the Roll button and show it.
	if !p2_rolled:
		confirm_button.visible = true
		confirm_button.disabled = false
		confirm_button_label.text = "ROLL"
	else:
		confirm_button.visible = false
		confirm_button.disabled = true
		p2_dice_prefab.visible = true
	
	# 4) If the opponent has rolled, show their result
	if p1_rolled:
		p1_dice_prefab.visible = true
	
	# 5) If both players have completed their roll, turn the confirm button into a Begin Game button (and flag boolean in this context)
	if p1_rolled && p2_rolled:
		prio_complete = true
		confirm_button_label.text = "BEGIN GAME"
		confirm_button.disabled = false
		confirm_button.visible = true
	
func get_context_name() -> String:
	return "Priority_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# No behaviour
	return true

func pressed_confirm() -> bool:
	# First, determine whether the button is acting as a Roll button or a Begin Game button
	if prio_complete == false:
		#client_manager.currently_rolling = true
		#ui_manager.run_priority_roll(client_manager.match_state.player_data[client_manager.local_player_index].prio_result)
		p2_dice_prefab.visible = true
		client_manager.notify_roll_completed()
		return true
	
	# Prio is complete and Begin Game button has been pressed - destroy this context!
	print("Pressed Begin Game!")
	return false

func pressed_cancel() -> bool:
	# No behaviour (cancel button does not exist in this context)
	return true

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
	print("CLEANED UP PRIO CONTEXT!")
	prio_container.queue_free()
