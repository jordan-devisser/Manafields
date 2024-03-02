extends CanvasLayer

@onready var text_field_container = $List_Select_Panel/MarginContainer/HBoxContainer
@onready var text_field = $List_Select_Panel/MarginContainer/HBoxContainer/LineEdit

@onready var updates_label = $List_Select_Panel/MarginContainer/Updates_Label

@onready var new_game_pref = $New_Game_Preference_Checkbox

func attempt_join():
	# Hide the text container
	text_field_container.visible = false
	
	# Show the updates label
	updates_label.visible = true
	
	# Subscribe to signals from NetworkSettings
	NetworkSettings.joining_server.connect(self._on_joining_server)
	NetworkSettings.peer_discovered.connect(self._on_peer_discovered)
	NetworkSettings.handshake_sent.connect(self._on_handshake_sent)
	NetworkSettings.handshake_received.connect(self._on_handshake_received)
	NetworkSettings.waiting_for_server.connect(self._on_waiting_for_server)
	NetworkSettings.client_version_mismatch.connect(self._on_client_version_mismatch)
	NetworkSettings.server_attempted_resume.connect(self._on_server_attempted_resume)
	NetworkSettings.client_timed_out.connect(self._on_client_timed_out)
	NetworkSettings.peer_army_list_invalid.connect(self._on_peer_army_list_invalid)
	NetworkSettings.peer_rejected_list.connect(self._on_peer_rejected_list)
	
	var join_code = text_field.text
	NetworkSettings.join_game(MatchSettings.p2_army_list_basic, join_code + "zzzzzzzzzzzzzzz")

func _on_join_button_pressed():
	if text_field.text != "":
		new_game_pref.visible = false
		attempt_join()

func _on_line_edit_text_submitted(_new_text):
	_on_join_button_pressed()

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

# PROGRESS UPDATE SIGNALS (track which type was the latest, track number of times it is emitted, animate dots to show this)

func _on_joining_server():
	updates_label.text = "Attempting to join..."

func _on_peer_discovered():
	updates_label.text = "Successfully joined! Awaiting handshake..."

func _on_handshake_sent():
	updates_label.text = "Sending handshake..."

func _on_handshake_received():
	updates_label.text = "Handshake received!"

func _on_waiting_for_server():
	updates_label.text = "Waiting for server to begin the game..."

func _on_client_version_mismatch():
	updates_label.text = "Match cancelled:\nClient versions did not match!"

func _on_server_attempted_resume():
	updates_label.text = "Match cancelled:\nServer attempted to resume an existing match."

func _on_client_timed_out():
	updates_label.text = "Connection to server timed out!\nPlease try again."

func _on_peer_army_list_invalid():
	updates_label.text = "Match cancelled:\nServer army list was invalid!"

func _on_peer_rejected_list():
	updates_label.text = "Match cancelled:\nServer could not validate your army list!"

func _on_new_game_preference_checkbox_toggled(toggled_on):
	MatchSettings.new_game_only = toggled_on
