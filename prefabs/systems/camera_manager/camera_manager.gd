extends Node2D

@onready var static_cam : Camera2D = get_node("Static_Camera")
@onready var zoom_pan_cam : Camera2D = get_node("Zoom_Pan_Camera")

@onready var current_cam : Camera2D = static_cam

@onready var grid_manager = get_parent()

@onready var game_log = $"../../UI_Manager/Game_Log_Panel"

var speed = 2
var margin = 50

var mouse_start_pos
var screen_start_pos
var dragging : bool

func _ready():
	activate_static_cam()

func _process(delta):
	if game_log.visible:
		# REALLY HACKY FIX TO STOP SCROLLS ON GAME LOG FROM CAUSING ZOOM
		return
	
	if Input.is_action_just_pressed("scroll_up") && grid_manager.mouse_is_on_game_board():
		if static_cam.is_current():
			activate_zoom_pan_cam()
	elif Input.is_action_just_pressed("scroll_down"):
		if zoom_pan_cam.is_current():
			activate_static_cam()
		dragging = false

func _input(event):
	if event.is_action("middle_click") && zoom_pan_cam.is_current():
		if event.is_pressed():
			mouse_start_pos = event.position
			screen_start_pos = zoom_pan_cam.position
			dragging = true
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		var new_position = ((mouse_start_pos - event.position) + screen_start_pos)
		if grid_manager.is_within_grid(grid_manager.grid_xy_from_vector(new_position)):
			zoom_pan_cam.position = new_position

func activate_static_cam():
	static_cam.make_current()
	current_cam = static_cam

func activate_zoom_pan_cam():
	zoom_pan_cam.make_current()
	current_cam = zoom_pan_cam

func set_zoom_cam_target(vector : Vector2):
	zoom_pan_cam.position = vector

