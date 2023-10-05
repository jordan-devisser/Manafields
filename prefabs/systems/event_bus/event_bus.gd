extends Node2D

signal init_state_ready(init_state : Dictionary)

# Match_Data submits init_state when ready, Event_Bus broadcasts it to listeners
func submit_init_state(init_state : Dictionary):
	init_state_ready.emit(init_state)


