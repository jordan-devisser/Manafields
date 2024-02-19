extends CanvasLayer

@onready var text_field_container = $List_Select_Panel/MarginContainer/HBoxContainer
@onready var text_field = $List_Select_Panel/MarginContainer/HBoxContainer/LineEdit

@onready var updates_label = $List_Select_Panel/MarginContainer/Updates_Label

func attempt_join():
	# Hide the text container
	text_field_container.visible = false
	
	# Show the updates label
	updates_label.visible = true
	
	# Subscribe to signals from NetworkSettings
	NetworkSettings.joining_server.connect(self._on_joining_server)
	NetworkSettings.peer_discovered.connect(self._on_peer_discovered)
	NetworkSettings.performing_handshake.connect(self._on_performing_handshake)
	NetworkSettings.handshake_complete.connect(self._on_handshake_complete)
	NetworkSettings.waiting_for_server.connect(self._on_waiting_for_server)
	
	var join_code = text_field.text
	NetworkSettings.join_game(MatchSettings.p2_army_list_basic, join_code + "zzzzzzzzzzzzzzz")

func _on_join_button_pressed():
	if text_field.text != "":
		attempt_join()

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_joining_server():
	updates_label.text = "Attempting to join..."

func _on_peer_discovered():
	updates_label.text = "Successfully joined! Awaiting handshake..."

func _on_performing_handshake():
	updates_label.text = "Performing handshake..."

func _on_handshake_complete():
	updates_label.text = "Handshake complete! Awaiting game start..."

func _on_waiting_for_server():
	updates_label.text = "Game has begun. Waiting for server..."
