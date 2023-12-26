extends CanvasLayer

@onready var deployment_tray_prefab = preload("res://prefabs/systems/ui_manager/deployment_tray.tscn")
@onready var deployment_tray_ui : ItemList = null
var deployment_tray_mapped_objects : Array = []
var deploy_tray_selected_unit : Unit = null

@onready var dice_roller_ui_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_roller_ui.tscn")
var dice_roller_ui = null

@onready var stats_mini_frame = get_node("Bottom_Left_Button_Container/Stats_Mini_Frame")

@onready var action_button_container = get_node("Action_Button_Container")
@onready var move_button = action_button_container.get_node("Move_Button")
@onready var fight_button = action_button_container.get_node("Fight_Button")
@onready var shoot_button = action_button_container.get_node("Shoot_Button")
@onready var ability_button = action_button_container.get_node("Ability_Button")
@onready var march_button = action_button_container.get_node("March_Button")
@onready var faction_button = action_button_container.get_node("Faction_Button")

enum Order_Button {NONE, MOVE, FIGHT, SHOOT, ABILITY, MARCH, FACTION}
var selected_order : Order_Button = Order_Button.NONE

@onready var bottom_left_button_container = get_node("Bottom_Left_Button_Container")
@onready var confirm_button = bottom_left_button_container.get_node("Confirm_Button")
@onready var cancel_button = bottom_left_button_container.get_node("Cancel_Button")

@onready var end_turn_button = bottom_left_button_container.get_node("End_Turn_Button")

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")

@onready var grid_toggle_button = get_node("Grid_Toggle_Button")

@onready var left_player_panel = get_node("Left_Margin_Container").get_node("Left_Player_Panel")
@onready var right_player_panel = get_node("Right_Margin_Container").get_node("Right_Player_Panel")

@onready var TEXTURES = {
	"humans": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/humans/human_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/humans/human_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/humans/human_cleric_no_anim.png")
	},
	"elves": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/elves/elf_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/elves/elf_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/elves/elf_cleric_no_anim.png")
	},
	"orcs": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cleric_no_anim.png")
	},
	"undead": {
		'infantry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_no_anim.png"),
		'cavalry': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_no_anim.png"),
		'archers': preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_no_anim.png"),
		'warmaster': preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png"),
		'wizard': preload("res://art/comissioned_placeholder/no_anims/undead/undead_wizard_no_anim.png"),
		'drummer': preload("res://art/comissioned_placeholder/no_anims/undead/undead_drummer_no_anim.png"),
		'cleric': preload("res://art/comissioned_placeholder/no_anims/undead/undead_cleric_no_anim.png"),
		'zombie': preload("res://art/comissioned_placeholder/no_anims/undead/undead_zombie_no_anim.png")
	}	
}

var state : Match_State = null

func _ready():
	disable_cancel_confirm_buttons()
	disable_end_turn_button()
	for child in get_node("Bottom_Left_Button_Container/Stats_Mini_Frame").get_children():
		print(child)

func _on_Deployment_Tray_item_selected(selection):
	deploy_tray_selected_unit = deployment_tray_mapped_objects[selection]

func _process(delta):
	if state != null:
		# DEPLOY LOOP: deploy a unit onclick
		if state.is_deploy_loop && Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) && deploy_tray_selected_unit != null:
			client_manager.submit_action_deploy_unit(deploy_tray_selected_unit, grid_manager.grid_xy_from_mouse())

func _on_event_bus_state_ready(state):
	self.state = state
	if deployment_tray_ui != null:
		refresh_deployment_tray()
	
	update_player_panels()

func update_player_panels():
	var local_player_index = client_manager.local_player_index
	var other_player_index = 1 - local_player_index
	
	#order, morale, score, faction
	
	var left_order_points = 0
	var right_order_points = 0
	
	if self.state.is_game_loop || self.state.is_game_over:
		if self.state.active_player == local_player_index:
			right_order_points = self.state.order_points_remaining
		else:
			left_order_points = self.state.order_points_remaining
	
	left_player_panel.update_player_panel(left_order_points, self.state.player_data[other_player_index].morale, self.state.player_data[other_player_index].score, self.state.player_data[local_player_index].score, self.state.player_data[other_player_index].army_list.faction, self.state.player_data[other_player_index].army_list.general.unit_name)
	right_player_panel.update_player_panel(right_order_points, self.state.player_data[local_player_index].morale, self.state.player_data[local_player_index].score, self.state.player_data[other_player_index].score, self.state.player_data[local_player_index].army_list.faction, self.state.player_data[local_player_index].army_list.general.unit_name)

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
	
	for unit in state.player_data[player].deployment_tray:
		deployment_tray_ui.add_item("", TEXTURES[unit.faction][unit.unit_name], true)
		deployment_tray_mapped_objects.append(unit)

func run_priority_roll(result : int):
	# do not allow new dice rollers to be instantiated while one exists
	if (dice_roller_ui == null):
		dice_roller_ui = dice_roller_ui_prefab.instantiate()
		add_child(dice_roller_ui) # add before init call, else dice_roller cannot get nodes from tree
		
		dice_roller_ui.init_priority_roll(self, result)

func run_combat_roll(to_hit_results : Array, to_hit_target : int, to_break_results : Array, to_break_target : int, total_damage : int):
	if (dice_roller_ui == null):
		dice_roller_ui = dice_roller_ui_prefab.instantiate()
		add_child(dice_roller_ui)
		
		dice_roller_ui.init_combat_roll(self, to_hit_results, to_hit_target, to_break_results, to_break_target, total_damage)

func notify_dice_roller_completed():
	dice_roller_ui.queue_free()
	dice_roller_ui = null
	client_manager.notify_roll_completed()

func close_deployment_tray():
	if deployment_tray_ui != null:
		deployment_tray_ui.queue_free()
		deployment_tray_ui = null

func nullify_normal_actions_menu():
	update_move_button(false, -1)
	update_fight_button(false, -1)
	update_shoot_button(false, -1)
	update_ability_button(false, -1)

	selected_order = Order_Button.NONE

func nullify_multi_cost_actions_menu():
	update_march_button(false, -1, -1)
	update_faction_button(false)

func update_move_button(can_move : bool, move_cost : int):
	if move_cost == -1:
		move_cost = 1
	
	move_button.set_order_button(move_cost, 0, can_move)

func update_fight_button(can_fight : bool, fight_cost : int):
	if fight_cost == -1:
		fight_cost = 1
	
	fight_button.set_order_button(fight_cost, 0, can_fight)

func update_shoot_button(can_shoot : bool, shoot_cost : int):
	if shoot_cost == -1:
		shoot_cost = 2
	
	shoot_button.set_order_button(shoot_cost, 0, can_shoot)

func update_ability_button(can_ability : bool, ability_cost : int):
	if ability_cost == -1:
		ability_cost = 1
	
	ability_button.set_order_button(ability_cost, 0, can_ability)

func update_march_button(can_march : bool, order_points_cost : int, morale_cost : int):
	if order_points_cost == -1 || morale_cost == -1:
		order_points_cost = 3
		morale_cost = 1
	
	march_button.set_order_button(order_points_cost, morale_cost, can_march)

func update_faction_button(can_faction : bool):
	faction_button.set_order_button(0, 5, can_faction)

func _on_event_bus_entered_phase_priority():
	close_deployment_tray()

func _on_event_bus_switched_hotseat_player(player_index):
	update_player_panels()
	
	if state.is_deploy_loop:
		refresh_deployment_tray()

func get_selected_order():
	if selected_order == Order_Button.MOVE:
		return "MOVE"
	elif selected_order == Order_Button.FIGHT:
		return "FIGHT"
	elif selected_order == Order_Button.SHOOT:
		return "SHOOT"
	elif selected_order == Order_Button.ABILITY:
		return "ABILITY"
	elif selected_order == Order_Button.MARCH:
		return "MARCH"
	elif selected_order == Order_Button.FACTION:
		return "FACTION"
	elif selected_order == Order_Button.NONE:
		return ""

func set_selected_order(order : String):
	if order == "MOVE":
		selected_order = Order_Button.MOVE
	elif order == "FIGHT":
		selected_order = Order_Button.FIGHT
	elif order == "SHOOT":
		selected_order = Order_Button.SHOOT
	elif order == "ABILITY":
		selected_order = Order_Button.ABILITY
	elif order == "MARCH":
		selected_order = Order_Button.MARCH
	elif order == "FACTION":
		selected_order = Order_Button.FACTION

func enable_cancel_confirm_buttons(order_points_cost : int, morale_points_cost : int):
	disable_end_turn_button()
	
	confirm_button.modulate.a = 1
	confirm_button.visible = true
	confirm_button.disabled = false
	confirm_button.update_confirm_button(order_points_cost, morale_points_cost)
	
	cancel_button.visible = true
	cancel_button.disabled = false

func disable_cancel_confirm_buttons():
	confirm_button.modulate.a = 0.6
	confirm_button.visible = false
	confirm_button.disabled = true
	confirm_button.update_confirm_button(-1, -1)
	
	cancel_button.visible = false
	cancel_button.disabled = true

func disable_confirm_button(disable : bool):
	confirm_button.disabled = disable
	
	if disable:
		confirm_button.modulate.a  = 0.6
	else:
		confirm_button.modulate.a = 1

func enable_end_turn_button():
	disable_cancel_confirm_buttons()
	var spacer = bottom_left_button_container.get_node("End_Turn_Spacer")
	
	spacer.visible = true
	end_turn_button.visible = true
	end_turn_button.disabled = false

func disable_end_turn_button():
	var spacer = bottom_left_button_container.get_node("End_Turn_Spacer")
	
	spacer.visible = false
	end_turn_button.visible = false
	end_turn_button.disabled = true

func _on_move_button_pressed():
	selected_order = Order_Button.MOVE

func _on_fight_button_pressed():
	selected_order = Order_Button.FIGHT

func _on_shoot_button_pressed():
	selected_order = Order_Button.SHOOT

func _on_ability_button_pressed():
	selected_order = Order_Button.ABILITY

func _on_march_button_pressed():
	selected_order = Order_Button.MARCH

func _on_faction_button_pressed():
	selected_order = Order_Button.FACTION

func _on_confirm_button_pressed():
	pass

func _on_cancel_button_pressed():
	pass

func _on_grid_toggle_button_pressed():
	client_manager.toggle_grid()

func _on_end_turn_button_pressed():
	client_manager.submit_action_end_turn()
