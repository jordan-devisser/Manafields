extends CanvasLayer

@onready var deployment_tray_prefab = preload("res://prefabs/systems/ui_manager/deployment_tray.tscn")
@onready var deployment_tray_ui : ItemList = null
var deployment_tray_mapped_objects : Array = []
var deploy_tray_selected_unit : Unit = null

@onready var dice_roller_ui_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_roller_ui.tscn")
var dice_roller_ui = null

@onready var action_button_container = get_node("Action_Button_Container")
@onready var move_button = action_button_container.get_node("Move_Button")
@onready var fight_button = action_button_container.get_node("Fight_Button")
@onready var shoot_button = action_button_container.get_node("Shoot_Button")
@onready var ability_button = action_button_container.get_node("Ability_Button")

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
	deploy_tray_selected_unit = deployment_tray_mapped_objects[selection]

func _process(delta):
	if state != null:
		# DEPLOY LOOP: deploy a unit onclick
		if state.is_deploy_loop && Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) && deploy_tray_selected_unit != null:
			client_manager.submit_action_deploy_unit(deploy_tray_selected_unit, grid_manager.grid_xy_from_mouse())
		# GAME LOOP: check for an empty space click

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
	deploy_tray_selected_unit = null
	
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
	if deployment_tray_ui != null:
		deployment_tray_ui.queue_free()
		deployment_tray_ui = null

func nullify_actions_menu():
	update_actions_menu(false, -1, false, -1, false, -1, false, -1)

func update_actions_menu(can_move : bool, move_cost : int, can_fight : bool, fight_cost : int, can_shoot : bool, shoot_cost : int, can_ability : bool, ability_cost : int):
	move_button.disabled = !can_move
	if move_cost == -1:
		move_button.text = "MOVE"
	else:
		move_button.text = "MOVE (" + str(move_cost) + ")"
	
	fight_button.disabled = !can_fight
	if fight_cost == -1:
		fight_button.text = "FIGHT"
	else:
		fight_button.text = "FIGHT (" + str(fight_cost) + ")"
	
	shoot_button.disabled = !can_shoot
	if shoot_cost == -1:
		shoot_button.text = "SHOOT"
	else:
		shoot_button.text = "SHOOT (" + str(shoot_cost) + ")"
	
	ability_button.disabled = !can_ability
	if ability_cost == -1:
		ability_button.text = "ABILITY"
	else:
		ability_button.text = "ABILITY (" + str(move_cost) + ")"

func _on_event_bus_entered_phase_priority():
	close_deployment_tray()

func _on_event_bus_switched_hotseat_player(player_index):
	if state.is_deploy_loop:
		refresh_deployment_tray()
