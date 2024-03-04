extends Node2D

signal entered_phase_awaiting()
signal entered_phase_match_setup()
signal entered_phase_deploy_loop()
signal entered_phase_priority()
signal entered_phase_game_loop()
signal entered_phase_game_over()

signal unit_clicked(unit_data : Unit, unit_position : Vector2)
signal empty_square_clicked(grid_xy : Vector2)
signal disable_camera_pan()
signal enable_camera_pan()

signal action_button_pressed(button : String)
signal confirm_button_pressed()
signal cancel_button_pressed()

signal switched_hotseat_player(player_index : int)
signal state_ready(state : Match_State)

# Client_Manager submits init_state when ready, Event_Bus broadcasts it to listeners
func submit_state(state : Match_State):
	#print("Event bus received state at: " + str(Time.get_time_string_from_system()))
	state_ready.emit(state)

func flag_entered_phase_awaiting():
	entered_phase_awaiting.emit()

func flag_entered_phase_match_setup():
	entered_phase_match_setup.emit()
	
func flag_entered_phase_deploy_loop():
	entered_phase_deploy_loop.emit()

func flag_entered_phase_priority():
	entered_phase_priority.emit()
	
func flag_entered_phase_game_loop():
	entered_phase_game_loop.emit()
	
func flag_entered_phase_game_over():
	entered_phase_game_over.emit()

func flag_switched_hotseat_player(player_index : int):
	switched_hotseat_player.emit(player_index)

func flag_unit_clicked(unit_data : Unit, unit_position : Vector2):
	unit_clicked.emit(unit_data, unit_position)

func flag_empty_square_clicked(grid_xy : Vector2):
	empty_square_clicked.emit(grid_xy)
	
func flag_disable_camera_pan():
	disable_camera_pan.emit()

func flag_enable_camera_pan():
	enable_camera_pan.emit()

func _on_move_button_pressed():
	action_button_pressed.emit("MOVE")

func _on_fight_button_pressed():
	action_button_pressed.emit("FIGHT")

func _on_shoot_button_pressed():
	action_button_pressed.emit("SHOOT")

func _on_ability_button_pressed():
	action_button_pressed.emit("ABILITY")

func _on_march_button_pressed():
	action_button_pressed.emit("MARCH")

func _on_faction_button_pressed():
	action_button_pressed.emit("FACTION")

func _on_confirm_button_pressed():
	confirm_button_pressed.emit()

func _on_cancel_button_pressed():
	cancel_button_pressed.emit()
