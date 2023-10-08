extends Node2D

signal init_state_ready(init_state : Match_State)

# Client_Manager submits init_state when ready, Event_Bus broadcasts it to listeners
func submit_init_state(init_state : Match_State):
	init_state_ready.emit(init_state)


