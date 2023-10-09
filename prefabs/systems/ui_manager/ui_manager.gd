extends CanvasLayer

@onready var deployment_tray_prefab = preload("res://prefabs/systems/ui_manager/deployment_tray.tscn")
@onready var deployment_tray_ui : ItemList = null

@onready var TEXTURES = {
	'infantry': preload("res://art/placeholder/spr_infantry.png"),
	'cavalry': preload("res://art/placeholder/sprite_cavalry.png"),
	'archers': preload("res://art/placeholder/sprite_archers.png"),
	'warmaster': preload("res://art/placeholder/sprite_warmaster.png"),
	'wizard': preload("res://art/placeholder/sprite_wizard.png"),
	'drummer': preload("res://art/placeholder/sprite_drummer.png"),
	'cleric': preload("res://art/placeholder/sprite_cleric.png")
}

var state : Match_State = null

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
	
func refresh_deployment_tray():
	# clear all items from the tray
	deployment_tray_ui.clear()
	
	for unit in state.player_1_deployment_tray:
		deployment_tray_ui.add_item(unit.unit_name, TEXTURES[unit.unit_name], true)

func _on_event_bus_entered_phase_game_loop():
	close_deployment_tray()

func close_deployment_tray():
	deployment_tray_ui.queue_free()
	deployment_tray_ui == null
