extends CenterContainer

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var ui_manager = get_tree().get_root().get_node("Main").get_node("UI_Manager")

@onready var confirm_button = get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("Priority_Button")
@onready var confirm_button_label = confirm_button.get_node("Priority_Button_Label")

@onready var p1_texture = get_node("HBoxContainer").get_node("P1_Frame").get_node("P1_Sprite_Texture")
@onready var p1_dice_prefab = get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("P1_Dice_Prefab")

@onready var p2_texture = get_node("HBoxContainer").get_node("P2_Frame").get_node("P2_Sprite_Texture")
@onready var p2_dice_prefab = get_node("HBoxContainer").get_node("Priority_Slots_Texture").get_node("P2_Dice_Prefab")

var prio_complete : bool = false

func _ready():
	pass
	
func _process(delta):
	update_ui()

func update_ui():
	# 3) IF P2 (LOCAL PLAYER) HAS NOT ROLLED YET, SET BUTTON STATE TO "ROLL"
	
	# 4) ELSE, IF P2 HAS ROLLED BUT P1 HAS NOT, HIDE BUTTON
	
	# 5) ELSE, IF BOTH PLAYERS HAVE ROLLED, SET BUTTON STATE TO "BEGIN GAME"
	
	var state : Match_State = client_manager.match_state
	var local_player : int = client_manager.local_player_index
	var opponent : int = 1 - local_player
	
	# 1) LOAD THE PLAYER PROFILE PICTURES
	var left_texture = ui_manager.get_node("Left_Margin_Container").get_node("Left_Player_Panel").get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture").texture
	var right_texture = ui_manager.get_node("Right_Margin_Container").get_node("Right_Player_Panel").get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture").texture
	
	p1_texture.texture = left_texture
	p2_texture.texture = right_texture
	
	# 2) DETERMINE WHICH PLAYERS HAVE COMPLETED THEIR ROLLS
	var p1_rolled = !state.player_data[opponent].awaiting_prio
	var p2_rolled = !state.player_data[local_player].awaiting_prio
	
	# 3) SET FACE VALUES ON DICE, THEN: SHOW DICE FOR PLAYERS WHO HAVE ROLLED, HIDE DICE FOR PLAYERS THAT HAVEN'T
	p1_dice_prefab.set_face_value(state.player_data[opponent].prio_result, false)
	p2_dice_prefab.set_face_value(state.player_data[local_player].prio_result, false)
	
	if p1_rolled:
		p1_dice_prefab.visible = true
	else:
		p1_dice_prefab.visible = false
	
	if p2_rolled:
		p2_dice_prefab.visible = true
	else:
		p2_dice_prefab.visible = false
	
	# 4) IF LOCAL PLAYER (P2) HAS NOT ROLLED YET, SHOW ROLL BUTTON
	if !p2_rolled:
		confirm_button.visible = true
		confirm_button_label.text = "ROLL!"
	
	elif p2_rolled && !p1_rolled:
		confirm_button.visible = false
	
	elif p2_rolled && p1_rolled:
		prio_complete = true
		confirm_button.visible = true
		confirm_button_label.text = "BEGIN GAME"
	
func _on_priority_button_pressed():
	client_manager._on_event_bus_confirm_button_pressed()
