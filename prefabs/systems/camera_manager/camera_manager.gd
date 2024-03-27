extends Camera2D

@onready var game_log = get_parent().get_node("UI_Manager/Game_Log_Panel")
@onready var left_army_list = get_parent().get_node("UI_Manager/Left_Army_List_Panel")
@onready var right_army_list = get_parent().get_node("UI_Manager/Right_Army_List_Panel")
@onready var stats_panel = get_parent().get_node("UI_Manager/Stats_Panel_Maximised")

var zoom_speed: float = 0.05
var pan_speed: float = 2.0
var min_zoom: Vector2 = self.zoom
var max_zoom: Vector2 = Vector2(2, 2)
var starting_cam_pos = null
var starting_zoom = null
var touch_positions: Dictionary = {}
var start_touch_distance = null
var start_touch_zoom = null
var just_ended_zoom = false
var should_pan = true

func _ready():
	# Set the camera limits to it's startup view
	var viewport_size = get_viewport_rect().size
	starting_cam_pos = get_screen_center_position()
	starting_zoom = zoom
	self.limit_left = starting_cam_pos.x - (viewport_size.x / 2) / zoom.x
	self.limit_right = starting_cam_pos.x + (viewport_size.x / 2) / zoom.x
	self.limit_bottom = starting_cam_pos.y + (viewport_size.y / 2) / zoom.y
	self.limit_top = starting_cam_pos.y - (viewport_size.y / 2) / zoom.y

func _unhandled_input(event):
	# If zoomed all the way out, reset camera to starting position
	if zoom == starting_zoom:
		global_position = starting_cam_pos
		
	if game_log.visible or left_army_list.visible or right_army_list.visible or stats_panel.visible:
		# REALLY HACKY FIX TO STOP SCROLLS ON GAME LOG FROM CAUSING ZOOM
		return
	
	# Zoom with mouse
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom = Vector2(max(min_zoom.x, zoom.x - zoom_speed), max(min_zoom.y, zoom.y - zoom_speed))
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom = Vector2(min(max_zoom.x, zoom.x + zoom_speed), min(max_zoom.y, zoom.y + zoom_speed))
	
	# Pan with mouse
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		global_position -= event.relative * pan_speed * zoom

	elif event is InputEventScreenTouch:
		if event.pressed:
			touch_positions[event.index] = event.position
		else:
			touch_positions.erase(event.index)
		
		# Lets start our zoom
		if touch_positions.size() == 2:
			start_touch_distance = touch_positions[0].distance_to(touch_positions[1])
			start_touch_zoom = zoom
		else:
			start_touch_distance = null
			start_touch_zoom = null
			just_ended_zoom = true
	
	elif event is InputEventScreenDrag:
		touch_positions[event.index] = event.position
		
		# Touch zoom
		if start_touch_distance:
			var current_touch_distance = touch_positions[0].distance_to(touch_positions[1])
			var zoom_factor = start_touch_distance / current_touch_distance
			zoom = Vector2(
				clamp((start_touch_zoom.x / zoom_factor), min_zoom.x, max_zoom.x),
				clamp((start_touch_zoom.y / zoom_factor), min_zoom.y, max_zoom.y)
			)
			
		# Touch pan
		elif touch_positions.size() == 1 and should_pan:
			if just_ended_zoom:
				# When you release one finger after a zoom, sometimes the camera
				# jumps because event.relative is large
				just_ended_zoom = false
			else:
				global_position -= event.relative * pan_speed * zoom

func _on_event_bus_disable_camera_pan():
	should_pan = false

func _on_event_bus_enable_camera_pan():
	should_pan = true
