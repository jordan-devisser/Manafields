extends CanvasLayer

@onready var dice_roller_ui_prefab = preload("res://prefabs/systems/ui_manager/dice_roller_ui/dice_roller_ui.tscn")
var dice_roller_ui = null

@onready var tooltip = $Tooltip_Label
var tooltip_fade_timer : Timer = null
var hide_tooltip : bool = false
const TOOLTIP_DEFAULT_VISIBILITY = 0.8

@onready var game_over_prefab = preload("res://prefabs/ui_prefabs/game_over_panel.tscn")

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

@onready var game_log_panel = get_node("Game_Log_Panel")

@onready var bottom_left_button_container = get_node("Bottom_Left_Button_Container")
@onready var confirm_button = bottom_left_button_container.get_node("Confirm_Button")
@onready var cancel_button = bottom_left_button_container.get_node("Cancel_Button")

@onready var end_turn_button = bottom_left_button_container.get_node("End_Turn_Button")

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")

@onready var grid_toggle_button = get_node("Grid_Toggle_Button")

@onready var left_player_panel = get_node("Left_Margin_Container").get_node("Left_Player_Panel")
@onready var right_player_panel = get_node("Right_Margin_Container").get_node("Right_Player_Panel")

@onready var stats_panel_maximised = get_node("Stats_Panel_Maximised")

@onready var center_container = get_node("CenterContainer")
@onready var turn_banner_prefab = preload("res://prefabs/ui_prefabs/new_turn_banner.tscn")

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

func _process(delta):
	if Input.is_action_just_pressed("arrow_up"):
		if self.visible:
			self.visible = false
		else:
			self.visible = true

func _on_event_bus_state_ready(_new_state : Match_State):
	if self.state != null && self.state.active_player != _new_state.active_player:
		var banner = turn_banner_prefab.instantiate()
		banner.init_text("Player " + str(_new_state.active_player + 1) + "'s Turn!")
		center_container.add_child(banner)
		
	self.state = _new_state
	update_player_panels()
	game_log_panel.update_game_log(state.game_summary)

func update_player_panels():
	var local_player_index = client_manager.local_player_index
	var other_player_index = 1 - local_player_index
	
	# If this is an online game, update the status icon
	if MatchSettings.is_online_game:
		# Enable opponent icon, disable your own
		right_player_panel.show_status_icon(false)
		left_player_panel.show_status_icon(true)
		# Check connection state for opponent
		left_player_panel.update_status_icon(NetworkSettings.connected_peer.matcha_peer.is_connected)
	
	if self.state == null:
		return
	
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
		order_points_cost = 1
		morale_cost = 1
	
	march_button.set_order_button(order_points_cost, morale_cost, can_march)

func update_faction_button(can_faction : bool):
	faction_button.set_order_button(0, 5, can_faction)

func show_game_over_screen():
	var winner
	var loser
	if state.player_data[0].score > state.player_data[1].score:
		winner = 0
		loser = 1
	else:
		winner = 1
		loser = 0
	
	var winner_faction = state.player_data[winner].army_list.faction
	var loser_faction = state.player_data[loser].army_list.faction
	
	var winner_general_name = state.player_data[winner].army_list.general.unit_name
	var loser_general_name = state.player_data[loser].army_list.general.unit_name
	
	var winner_score = state.player_data[winner].score
	var loser_score = state.player_data[loser].score
	
	var game_over_panel = game_over_prefab.instantiate()
	center_container.add_child(game_over_panel)
	game_over_panel.init_game_over_panel(winner_faction, winner_general_name, winner_score, loser_faction, loser_general_name, loser_score)

func _on_event_bus_switched_hotseat_player(player_index):
	update_player_panels()

func set_active_order_button(order_name : String):
	move_button.set_button_default()
	fight_button.set_button_default()
	shoot_button.set_button_default()
	ability_button.set_button_default()
	march_button.set_button_default()
	faction_button.set_button_default()
	
	# Passing in NONE sets all buttons to default state
	if order_name == "NONE":
		return
	
	if order_name == "MOVE":
		move_button.set_button_active()
	elif order_name == "FIGHT":
		fight_button.set_button_active()
	elif order_name == "SHOOT":
		shoot_button.set_button_active()
	elif order_name == "ABILITY":
		ability_button.set_button_active()
	elif order_name == "MARCH":
		march_button.set_button_active()
	elif order_name == "FACTION":
		faction_button.set_button_active()
	else:
		assert(false, "ERROR: Attempted to change active state of button, but corresponding state " + str(order_name) + " was not recognised!")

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

func add_combat_summary(combat_summary : Control):
	get_node("CenterContainer").add_child(combat_summary)

func clear_tooltip():
	tooltip.text = ""

func set_tooltip_constant(message : String):
	tooltip.text = message

func set_tooltip_fade(message : String, fade_time : float):
	tooltip.text = message
	
	if tooltip_fade_timer != null:
		tooltip_fade_timer.stop()
		tooltip_fade_timer.queue_free()
	
	tooltip_fade_timer = Timer.new()
	tooltip_fade_timer.wait_time = fade_time
	tooltip_fade_timer.autostart = true
	tooltip_fade_timer.one_shot = true
	tooltip_fade_timer.timeout.connect(func():
		tooltip.text = ""
	)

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

func _on_stats_frame_button_pressed():
	stats_panel_maximised.visible = !stats_panel_maximised.visible

func _on_game_log_panel_close_log_pressed():
	game_log_panel.visible = false

func _on_game_log_button_pressed():
	if client_manager.match_state != null:
		if client_manager.match_state.is_game_loop || client_manager.match_state.is_game_over:
			game_log_panel.visible = true

# THESE ARE NOT MOBILE FRIENDLY
func _on_tooltip_mouse_entered():
	if !hide_tooltip:
		tooltip.modulate.a = 0.1

func _on_tooltip_mouse_exited():
	if !hide_tooltip:
		tooltip.modulate.a = TOOLTIP_DEFAULT_VISIBILITY

func _on_tooltip_input_event(viewport, event, shape_idx):
	if Input.is_action_just_pressed("click"):
		if tooltip.modulate.a > 0:
			hide_tooltip = true
			tooltip.modulate.a = 0
		else:
			hide_tooltip = false
			tooltip.modulate.a = TOOLTIP_DEFAULT_VISIBILITY
