extends Node2D

@onready var static_cam : Camera2D = get_node("Static_Camera")
@onready var zoom_pan_cam : Camera2D = get_node("Zoom_Pan_Camera")

@onready var current_cam : Camera2D = static_cam

var speed = 200
var margin = 50

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			if static_cam.is_current():
				set_zoom_cam_target()
				zoom_pan_cam.make_current()
				current_cam = zoom_pan_cam
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if zoom_pan_cam.is_current():
				static_cam.make_current()
				current_cam = static_cam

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

func set_zoom_cam_target():
	# TO-DO: Adjust this so that the target of the zoom is not centered as such, but
	# remains beneath the cursor upon switching to the zoom cam...
	zoom_pan_cam.position = get_global_mouse_position()

