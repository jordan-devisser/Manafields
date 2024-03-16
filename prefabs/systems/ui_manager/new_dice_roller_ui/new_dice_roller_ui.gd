extends Control
class_name New_Dice_Roller_UI

@onready var STEP_TABS = {
	"step_1": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_1_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_1_Tab/Expanded_Label,
	},
	"step_2": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_2_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_2_Tab/Expanded_Label,
	},
	"step_3": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_3_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_3_Tab/Expanded_Label,
	},
	"step_4": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_4_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_4_Tab/Expanded_Label,
	},
	"step_5": {
		"collapsed_label": $Step_Tabs_HBoxContainer/Step_5_Tab/Collapsed_Label,
		"expanded_label": $Step_Tabs_HBoxContainer/Step_5_Tab/Expanded_Label,
	}
}

@onready var DICE_ROWS = {
	"face_1": {
		"delete_button": $Dice_Container/Delete_1_Button,
		"success_spawns": $Dice_Container/Delete_1_Button/Face_1_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_1_Button/Face_1_Fail_Spawns,
	},
	"face_2": {
		"delete_button": $Dice_Container/Delete_2_Button,
		"success_spawns": $Dice_Container/Delete_2_Button/Face_2_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_2_Button/Face_2_Fail_Spawns,
	},
	"face_3": {
		"delete_button": $Dice_Container/Delete_3_Button,
		"success_spawns": $Dice_Container/Delete_3_Button/Face_3_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_3_Button/Face_3_Fail_Spawns,
	},
	"face_4": {
		"delete_button": $Dice_Container/Delete_4_Button,
		"success_spawns": $Dice_Container/Delete_4_Button/Face_4_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_4_Button/Face_4_Fail_Spawns,
	},
	"face_5": {
		"delete_button": $Dice_Container/Delete_5_Button,
		"success_spawns": $Dice_Container/Delete_5_Button/Face_5_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_5_Button/Face_5_Fail_Spawns,
	},
	"face_6": {
		"delete_button": $Dice_Container/Delete_6_Button,
		"success_spawns": $Dice_Container/Delete_6_Button/Face_6_Success_Spawns,
		"fail_spawns": $Dice_Container/Delete_6_Button/Face_6_Fail_Spawns,
		"auto_spawns": $Dice_Container/Delete_6_Button/Face_6_Auto_Spawns
	}
}

@onready var to_hit_highlight = $To_Hit_Highlight
@onready var armour_highlight = $Armour_Highlight
@onready var damage_highlight = $Damage_Highlight

@onready var roll_to_hit_button = $Roll_To_Hit_Button
@onready var roll_to_break_button = $Roll_To_Break_Button
@onready var continue_button = $Continue_Button

@onready var attacker_sprite = $Attacker_Unit_Container/VBoxContainer/Unit_Sprite_Container/User_Texture
@onready var attacker_hp_label = $Attacker_Unit_Container/VBoxContainer/HBoxContainer/HP_Label
@onready var attacker_to_hit_label = $Attacker_Unit_Container/VBoxContainer/HBoxContainer2/To_Hit_Label
@onready var attacker_damage_label = $Attacker_Unit_Container/VBoxContainer/HBoxContainer3/Damage_Label

@onready var target_sprite = $Target_Unit_Container/VBoxContainer/Unit_Sprite_Container/User_Texture
@onready var target_hp_label = $Target_Unit_Container/VBoxContainer/HBoxContainer/HP_Label
@onready var target_armour_label = $Target_Unit_Container/VBoxContainer/HBoxContainer2/Armour_Label
@onready var skull_texture = $Target_Unit_Container/VBoxContainer/Unit_Sprite_Container/Skull_Texture

@onready var total_damage_label = $Total_Damage_Label

var data : Pending_Combat_Data = null
var attacker : Unit = null
var target : Unit = null

var ui_manager = null

enum Phase { NONE, ROLL_TO_HIT, REMOVE_HIT_FAILS, ROLL_TO_BREAK, REMOVE_BREAK_FAILS, FINAL_RESULTS }
var phase : Phase = Phase.NONE

var roll_to_hit_setup_complete : bool = false
var remove_hit_fails_setup_complete : bool = false
var roll_to_break_setup_complete : bool = false
var remove_break_fails_setup_complete : bool = false
var final_results_setup_complete : bool = false

func init_roll(ui_manager, data : Pending_Combat_Data, attacker_unit_data : Unit, target_unit_data : Unit):
	self.data = data
	self.attacker = attacker_unit_data
	self.target = target_unit_data

	self.ui_manager = ui_manager

	init_unit_panels()

	reset_all_dice()
	reset_all_highlights()
	hide_all_action_buttons()

	# After initialisation, kick off the state machine
	phase = Phase.ROLL_TO_HIT
	
	print("TO HIT RESULTS: " + str(data.to_hit_results))
	print("TO BREAK RESULTS: " + str(data.to_break_results))

func _process(delta):
	# Do not process the state machine until roll details are initialised
	if phase == Phase.NONE:
		return
	
	# Process finite state
	elif phase == Phase.ROLL_TO_HIT:
		process_roll_to_hit()
	elif phase == Phase.REMOVE_HIT_FAILS:
		process_remove_hit_fails()
	elif phase == Phase.ROLL_TO_BREAK:
		process_roll_to_break()
	elif phase == Phase.REMOVE_BREAK_FAILS:
		process_remove_break_fails()
	elif phase == Phase.FINAL_RESULTS:
		process_final_results()


func init_unit_panels():
	# Set the sprites for the units
	attacker_sprite.texture = GlobalTextures.STATIC_TEXTURES[attacker.faction][attacker.unit_name]
	target_sprite.texture = GlobalTextures.STATIC_TEXTURES[target.faction][target.unit_name]
	
	# Set the HP values for the units
	attacker_hp_label.text = str(attacker.hp_total - attacker.hp_lost) + " / " + str(attacker.hp_total)
	target_hp_label.text = str(target.hp_total - target.hp_lost) + " / " + str(target.hp_total)

	# Attacker: 
	
	#	Set the To Hit value (show as green if buff_to_hit == true)
	attacker_to_hit_label.text = str(data.to_hit_target) + "+"
	if data.buff_to_hit:
		attacker_to_hit_label.add_theme_color_override("font_color", Color.CYAN)

	#	Set the Damage value
	var damage
	var bonus = false
	
	if data is Pending_Melee_Data:
		damage = attacker.melee.damage
	elif data is Pending_Shoot_Data:
		damage = attacker.shooting.damage
		
	var this_damage = data.damage_per_dice
	if this_damage > damage:
		attacker_damage_label.add_theme_color_override("font_color", Color.CYAN)
		
	attacker_damage_label.text = str(this_damage) + "x"
	

	# Target:
	
	#	Set the Armour value (show as RED if buff_to_armour == true)
	target_armour_label.text = str(data.to_break_target) + "+"
	if data.buff_to_armour:
		target_armour_label.add_theme_color_override("font_color", Color("d43f2f"))

func reset_all_highlights():
	to_hit_highlight.visible = false
	damage_highlight.visible = false
	armour_highlight.visible = false

func reset_all_dice():
	for i in range(6):
		reset_dice_row(i + 1)

func reset_dice_row(face_value : int):
	var row = DICE_ROWS["face_" + str(face_value)]

	# Disable DELETE button for that row
	disable_delete_button(row.delete_button)

	# Iterate over successful dice textures in that row, and hide them all
	for dice in row.success_spawns.get_children():
		dice.self_modulate.a = 0

	# Iterate over failed dice textures in that row, and hide them all
	for dice in row.fail_spawns.get_children():
		dice.self_modulate.a = 0
	
	# IF FACE VALUE IS 6 - Hide Auto spawns also
	if face_value == 6:
		for dice in row.auto_spawns.get_children():
			dice.self_modulate.a = 0

func set_all_dice_green():
	# 80ffac
	for i in range(6):
		var value : int = i + 1
		
		var row = DICE_ROWS["face_" + str(value)]
		
		row.success_spawns.modulate = Color("80ffac")

func hide_all_action_buttons():
	roll_to_hit_button.visible = false
	roll_to_break_button.visible = false
	continue_button.visible = false

func minimise_all_tabs():
	for i in range(5):
		var tab = STEP_TABS["step_" + str(i + 1)]

		tab.expanded_label.visible = false
		tab.collapsed_label.visible = true

func disable_delete_button(button : Button):
	button.disabled = true
	button.self_modulate.a = 0.6

func enable_delete_button(button : Button):
	button.disabled = false
	button.self_modulate.a = 1

func process_roll_to_hit():
	if roll_to_hit_setup_complete == false:
		# Minimise all tabs, then expand the STEP 1: ROLL TO HIT tab
		minimise_all_tabs()
		STEP_TABS.step_1.expanded_label.visible = true
		STEP_TABS.step_1.collapsed_label.visible = false

		# Highlight the attacking unit panel, with emphasis on the To Hit value
		reset_all_highlights()
		to_hit_highlight.visible = true

		# Show the ROLL TO HIT button, setup event listener
		hide_all_action_buttons()
		roll_to_hit_button.visible = true
		roll_to_hit_button.connect("pressed", Callable(self._on_roll_to_hit_button_pressed))

		# Flag that setup for this stage has been completed
		roll_to_hit_setup_complete = true

func process_remove_hit_fails():
	if remove_hit_fails_setup_complete == false:
		# Minimise all tabs, then expand the STEP 2: REMOVE FAILS tab
		minimise_all_tabs()
		STEP_TABS.step_2.expanded_label.visible = true
		STEP_TABS.step_2.collapsed_label.visible = false

		# (NOTE: Delete buttons have already been activated, and listeners are attached)

		# Flag that setup for this stage has been completed
		remove_hit_fails_setup_complete = true
	
	# Check if all DELETE buttons are disabled (indicating all failures have been removed)
	var all_disabled = true
	for i in range(6):
		var value = i + 1

		if DICE_ROWS["face_" + str(value)].delete_button.disabled == false:
			all_disabled = false
			break
	
	# Once all failed Hit Rolls have been removed, decide how to progress
	if all_disabled:
		# If to_break_results has length zero, it indicates that all To Hit rolls failed, skip to conclusion
		if data.to_break_results.size() == 0:
			phase = Phase.FINAL_RESULTS
	
		# Otherwise, if at least one Hit roll succeeded, progress to rolling To Break
		elif data.to_break_results.size() > 0:
			phase = Phase.ROLL_TO_BREAK

func process_roll_to_break():
	if roll_to_break_setup_complete == false:
		# Minimise all tabs, then expand the STEP 3: ROLL TO BREAK tab
		minimise_all_tabs()
		STEP_TABS.step_3.expanded_label.visible = true
		STEP_TABS.step_3.collapsed_label.visible = false

		# Remove highlight from the attacking unit panel
		reset_all_highlights()

		# Highlight the target unit panel, with emphasis on the Armour value
		armour_highlight.visible = true

		# Show the Roll To Break button, and setup listener
		hide_all_action_buttons()
		roll_to_break_button.visible = true
		roll_to_break_button.connect("pressed", Callable(self._on_roll_to_break_button_pressed))

		# Flag that setup for this stage has been completed
		roll_to_break_setup_complete = true

func process_remove_break_fails():
	if remove_break_fails_setup_complete == false:
		# Minimise all tabs, then expand the STEP 4: REMOVE FAILS tab
		minimise_all_tabs()
		STEP_TABS.step_4.expanded_label.visible = true
		STEP_TABS.step_4.collapsed_label.visible = false

		# (NOTE: Delete buttons have already been activated, and listeners are attached)

		# Flag that setup for this stage has been completed
		remove_break_fails_setup_complete = true
	
	# Check if all DELETE buttons are disabled (indicating all failures have been removed)
	var all_disabled = true
	for i in range(6):
		var value = i + 1

		if DICE_ROWS["face_" + str(value)].delete_button.disabled == false:
			all_disabled = false
			break
	
	# Once all failed Break Rolls have been removed, progress to the conclusion
	if all_disabled:
		phase = Phase.FINAL_RESULTS

func process_final_results():
	if final_results_setup_complete == false:
		# Minimise all tabs, then expand the STEP 5: RESULTS tab
		minimise_all_tabs()
		STEP_TABS.step_5.expanded_label.visible = true
		STEP_TABS.step_5.collapsed_label.visible = false

		# Remove all unit panel highlights
		reset_all_highlights()

		# If at least one To Break roll succeeded:
		if data.total_damage > 0:
			# Highlight attacker panel, emphasis on Damage value
			damage_highlight.visible = true
			
			# Colour the remaining dice green
			set_all_dice_green()
			
			# Update the HP of the target
			target_hp_label.text = str(max(0, target.hp_total - target.hp_lost - data.total_damage)) + " / " + str(target.hp_total)

		# Show a banner announcing the total damage, with sprites
		total_damage_label.text = "TOTAL DAMAGE: " + str(data.total_damage)
		total_damage_label.visible = true
		
		# If the target was killed, replace their unit sprite with a skull (and colour the total damage red)
		if data.total_damage + target.hp_lost >= target.hp_total:
			skull_texture.visible = true
			target_sprite.self_modulate.a = 0.3
			
			total_damage_label.text += " (DEAD!)"
			total_damage_label.add_theme_color_override("font_color", Color("ef5758"))

		# Show the FINISH BUTTON, and set up a listener that calls UI_Manager.notify_dice_roller_completed
		hide_all_action_buttons()
		continue_button.visible = true
		continue_button.connect("pressed", Callable(self._on_continue_button_pressed))
		
		# Flag that setup for this stage has been completed
		final_results_setup_complete = true

func _on_roll_to_hit_button_pressed():
	# Play dice roll animation / sound
	# TODO: ^

	var num_fails : int = 0

	# Show To Hit results in tray (colour fails red)
	for i in range(6):
		var value : int = i + 1

		# Count the number of times this result appeared
		var count = data.to_hit_results.count(value)
		var dice
		
		# If the count is 0, skip this iteration of the loop
		if count == 0:
			continue
		
		# If this result is below the to_hit_target, use the fail row, otherwise use the success row.
		# Make the DELETE button available for failed rolls.
		if value < data.to_hit_target:
			dice = DICE_ROWS["face_" + str(value)].fail_spawns.get_children()
			enable_delete_button(DICE_ROWS["face_" + str(value)].delete_button)
			num_fails += 1
		else:
			dice = DICE_ROWS["face_" + str(value)].success_spawns.get_children()
		
		# A number of times equal to the appearances of this result in the roll, show a dice
		for j in range(min(13, count)):
			dice[j].self_modulate.a = 1
	
	# Set auto-6 To Hit rolls yellow
	for i in range(data.num_auto_6_to_hit):
		DICE_ROWS.face_6.auto_spawns.get_children()[i].self_modulate.a = 1

	# If this is an ONLINE GAME, send an event to opponent to notify them that the To Hit roll has been made
	if MatchSettings.is_online_game:
		# THIS IS NAUGHTY! Don't do this man, c'mon
		ui_manager.client_manager.server_facade.submit_activity_event("Rolled_To_Hit")

	# If there were any fails, progress to removal of failures
	if num_fails > 0:
		phase = Phase.REMOVE_HIT_FAILS

	# If there were no fails at all, progress straight to rolling To Break
	elif num_fails == 0:
		phase = Phase.ROLL_TO_BREAK

	# Hide this button again
	roll_to_hit_button.visible = false

func _on_roll_to_break_button_pressed():
	# Delete all existing dice from previous roll
	reset_all_dice()

	# Play dice roll animation / sound
	# TODO: ^

	var num_fails : int = 0

	# Show To Break results in tray (colour fails red)
	for i in range(6):
		var value : int = i + 1

		# Count the number of times this result appeared
		var count = data.to_break_results.count(value)
		var dice
		
		# If the count is 0, skip this iteration of the loop
		if count == 0:
			continue

		# If this result is below the to_hit_target, use the fail row, otherwise use the success row.
		# Make the DELETE button available for failed rolls.
		if value < data.to_break_target:
			dice = DICE_ROWS["face_" + str(value)].fail_spawns.get_children()
			enable_delete_button(DICE_ROWS["face_" + str(value)].delete_button)
			num_fails += 1
		else:
			dice = DICE_ROWS["face_" + str(value)].success_spawns.get_children()
		
		# A number of times equal to the appearances of this result in the roll, show a dice
		for j in range(min(13, count)):
			dice[j].self_modulate.a = 1
	
	# If this is an ONLINE GAME, send an event to opponent to notify them that the To Break roll has been made
	if MatchSettings.is_online_game:
		# THIS IS NAUGHTY! Don't do this man, c'mon
		ui_manager.client_manager.server_facade.submit_activity_event("Rolled_To_Break")

	# If there were any fails, progress to removal of failures
	if num_fails > 0:
		phase = Phase.REMOVE_BREAK_FAILS

	# If there were no fails at all, progress straight to the conclusion
	elif num_fails == 0:
		phase = Phase.FINAL_RESULTS

	# Hide this button again
	roll_to_break_button.visible = false

func _on_continue_button_pressed():
	if MatchSettings.is_online_game:
		# THIS IS NAUGHTY! Don't do this man, c'mon
		ui_manager.client_manager.server_facade.submit_activity_event("None")
		
	ui_manager.notify_dice_roller_completed()

func _on_delete_button_pressed(face_value : int):
	# This method takes care of disabling this button after press
	reset_dice_row(face_value)
