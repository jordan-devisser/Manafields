extends Sprite2D

var left_bound = Vector2(128, 414) # MAGIC NUMBERS, HARD-CODED
var right_bound = Vector2(606, 414)

var dragging : bool = false
var drag_offset = null

var bottom_player_y
var top_player_y

@onready var event_bus = get_tree().get_root().get_node("Main").get_node("Event_Bus")

func _ready():
	# DEBUG - IN THE MEANTIME, WHILE HOTSEAT ROTATION DOESN'T FLIP THE BOARD, MOVE DEPLOYMENT TRAY TO TOP OF SCREEN
	bottom_player_y = global_position.y
	top_player_y = global_position.y - 221
	
	if MatchSettings.is_hotseat_game:
		var local_player = get_tree().get_root().get_node("Main").get_node("Client_Manager").local_player_index
		if local_player == 1:
			global_position.y = top_player_y

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if dragging:
		global_position.x = lerp(global_position.x, get_global_mouse_position().x + drag_offset, 0.9)
		event_bus.flag_disable_camera_pan()
		
	if global_position.x <= left_bound.x:
		global_position.x = left_bound.x
	elif global_position.x >= right_bound.x:
		global_position.x = right_bound.x

func _on_slide_area_input_event(viewport, event, shape_idx):
	if Input.is_action_just_pressed("click"):
		dragging = true
		drag_offset = global_position.x - get_global_mouse_position().x
		event_bus.flag_disable_camera_pan()
		

func _on_release_area_input_event(viewport, event, shape_idx):
	if Input.is_action_just_released("click"):
		dragging = false
		drag_offset = null
		event_bus.flag_enable_camera_pan()

func _on_release_area_mouse_exited():
	dragging = false
	event_bus.flag_enable_camera_pan()
