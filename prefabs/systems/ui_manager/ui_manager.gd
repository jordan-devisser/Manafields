extends CanvasLayer

@onready var deployment_tray_prefab = preload("res://prefabs/systems/ui_manager/deployment_tray.tscn")
@onready var deployment_tray_ui : ItemList = null
var deployment_tray_mapped_objects : Array = []
var selected_unit : Unit = null

@onready var dice_roller_ui_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_roller_ui.tscn")
var dice_roller_ui = null

@onready var actions_menu_prefab = preload("res://prefabs/systems/ui_manager/actions_menu_prefab.tscn")
var actions_menu : ItemList = null

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")

@onready var TEXTURES = {
	'infantry': preload("res://art/comissioned_placeholder/infantry_no_anim.png"),
	'cavalry': preload("res://art/comissioned_placeholder/cavalry_no_anim.png"),
	'archers': preload("res://art/comissioned_placeholder/archer_no_anim.png"),
	'warmaster': preload("res://art/comissioned_placeholder/warmaster_no_anim.png"),
	'wizard': preload("res://art/comissioned_placeholder/wizard_no_anim.png"),
	'drummer': preload("res://art/comissioned_placeholder/drummer_no_anim.png"),
	'cleric': preload("res://art/comissioned_placeholder/cleric_no_anim.png")
}

var state : Match_State = null

func _on_Deployment_Tray_item_selected(selection):
	selected_unit = deployment_tray_mapped_objects[selection]

func _process(delta):
	# deploy a unit at grid space onclick
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) && selected_unit != null:
		client_manager.submit_action_deploy_unit(selected_unit, grid_manager.grid_xy_from_mouse())

func _on_event_bus_state_ready(state):
	self.state = state
	if deployment_tray_ui != null:
		refresh_deployment_tray()

func _on_event_bus_entered_phase_deploy_loop():
	if state == null:
		assert(false, "ERROR: UI_Manager attempted to fill deployment tray, but game state was null.")
	
	open_deployment_tray()
	refresh_deployment_tray()

func open_deployment_tray():
	deployment_tray_ui = deployment_tray_prefab.instantiate()
	add_child(deployment_tray_ui)
	
	# listen for selections from deployment tray
	deployment_tray_ui.connect("item_selected", Callable(self, "_on_Deployment_Tray_item_selected"))
	
func refresh_deployment_tray():
	# clear all items from the tray
	deployment_tray_ui.clear()
	deployment_tray_mapped_objects = []
	selected_unit = null
	
	var player = client_manager.local_player_index
	
	for unit in state.player_deployment_tray[player]:
		deployment_tray_ui.add_item("", TEXTURES[unit.unit_name], true)
		deployment_tray_mapped_objects.append(unit)

func run_priority_roll(result : int):
	# do not allow new dice rollers to be instantiated while one exists
	if (dice_roller_ui == null):
		dice_roller_ui = dice_roller_ui_prefab.instantiate()
		add_child(dice_roller_ui) # add before init call, else dice_roller cannot get nodes from tree
		
		dice_roller_ui.init_priority_roll(self, result)

func notify_dice_roller_completed():
	dice_roller_ui.queue_free()
	dice_roller_ui = null
	client_manager.notify_roll_completed()

func close_deployment_tray():
	deployment_tray_ui.queue_free()
	deployment_tray_ui = null

func show_actions_menu(click_position : Vector2, can_move, can_fight, can_shoot, can_ability):
	if actions_menu != null:
		actions_menu.queue_free()
		actions_menu = null
	
	actions_menu = actions_menu_prefab.instantiate()
	add_child(actions_menu)
	actions_menu.init_actions_menu(can_move, can_fight, can_shoot, can_ability)
	actions_menu.position = click_position

func _on_event_bus_entered_phase_priority():
	close_deployment_tray()
