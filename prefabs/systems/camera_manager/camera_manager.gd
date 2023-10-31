extends Node2D

@onready var static_cam : Camera2D = get_node("Static_Camera")
@onready var zoom_pan_cam : Camera2D = get_node("Zoom_Pan_Camera")

@onready var current_cam : Camera2D = static_cam

@onready var grid_manager = get_parent().get_node("Grid_Manager")

var speed = 200
var margin = 50

func _ready():
	activate_static_cam()

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP && grid_manager.mouse_is_on_game_board():
			if static_cam.is_current():
				set_zoom_cam_target_mouse()
				activate_zoom_pan_cam()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if zoom_pan_cam.is_current():
				activate_static_cam()

func follow_mouse(delta):
	var mouse_pos = get_global_mouse_position()
	var screen_size = get_viewport_rect().size
	var target_pos = Vector2(global_position.x, global_position.y)

	if mouse_pos.x < margin:
		target_pos.x -= speed * delta
	elif mouse_pos.x > screen_size.x - margin:
		target_pos.x += speed * delta

	if mouse_pos.y < margin:
		target_pos.y -= speed * delta
	elif mouse_pos.y > screen_size.y - margin:
		target_pos.y += speed * delta

	global_position = target_pos

func activate_static_cam():
	#grid_manager.hide_grid()
	static_cam.make_current()
	current_cam = static_cam

func activate_zoom_pan_cam():
	#grid_manager.show_grid()
	zoom_pan_cam.make_current()
	current_cam = zoom_pan_cam

func set_zoom_cam_target_mouse():
	# TO-DO: Adjust this so that the target of the zoom is not centered as such, but
	# remains beneath the cursor upon switching to the zoom cam...
	zoom_pan_cam.position = get_global_mouse_position()

func set_zoom_cam_target(vector : Vector2):
	zoom_pan_cam.position = vector

