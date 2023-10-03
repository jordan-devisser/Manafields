extends Node2D

enum State {AWAITING, DEPLOY_LOOP, GAME_LOOP, GAME_OVER}
var game_state : State = State.AWAITING

var turn_number : int = 0

var grid_array : Array = []
const GRID_HEIGHT : int = 23
const GRID_WIDTH : int = 31

func _ready():
	# TO-DO: ? PULL FROM SERVER INSTEAD
	init_grid()

func _process(delta):
	process_finite_state()

func init_grid():
	# TO-DO: ? RECEIVE GRID FROM SERVER AUTHORITY
	
	# for each x position create an array representing the y column
	for i in range(GRID_WIDTH):
		var y_column = []
		
		# for each y position, insert a default value
		for j in range(GRID_HEIGHT):
			y_column.append(0)
		
		grid_array.append(y_column)

func process_finite_state():
	if game_state == State.AWAITING:
		# DO AWAIT STUFF
		pass
	elif game_state == State.DEPLOY_LOOP:
		# DO DEPLOY STUFF
		pass
	elif game_state == State.GAME_LOOP:
		# DO GAME LOOP STUFF
		pass
	elif game_state == State.GAME_OVER:
		# DO GAME OVER STUFF
		pass




