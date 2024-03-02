extends CanvasLayer

var join_code : String = ""
@onready var join_code_label = $List_Select_Panel/MarginContainer/CenterContainer/VBoxContainer/Join_Code_Label

@onready var updates_label = $List_Select_Panel/MarginContainer/CenterContainer/VBoxContainer/Updates_Label

func _ready():
	# Subscribe to signals from NetworkSettings
	NetworkSettings.creating_server.connect(self._on_creating_server)
	NetworkSettings.peer_discovered.connect(self._on_peer_discovered)
	NetworkSettings.handshake_sent.connect(self._on_handshake_sent)
	NetworkSettings.handshake_received.connect(self._on_handshake_received)
	NetworkSettings.client_version_mismatch.connect(self._on_client_version_mismatch)
	NetworkSettings.client_refused_resume.connect(self._on_client_refused_resume)
	NetworkSettings.peer_army_list_invalid.connect(self._on_peer_army_list_invalid)
	NetworkSettings.peer_rejected_list.connect(self._on_peer_rejected_list)
	
	join_code_label.visible = false
	updates_label.text = "Creating server..."
	
	NetworkSettings.create_game(MatchSettings.p1_army_list_basic)

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_creating_server():
	join_code = str(NetworkSettings.room.id).substr(0, 5)
	join_code_label.text = "[center]" + join_code + "[/center]"
	join_code_label.visible = true
	updates_label.text = "Server created! Awaiting opponent..."

func _on_peer_discovered():
	updates_label.text = "Found an opponent! Awaiting handshake..."

func _on_handshake_sent():
	updates_label.text = "Sending handshake..."

func _on_handshake_received():
	updates_label.text = "Handshake received!"

func _on_client_version_mismatch():
	join_code_label.visible = false
	updates_label.text = "Match cancelled:\nClient versions did not match!"

func _on_client_refused_resume():
	join_code_label.visible = false
	updates_label.text = "Match cancelled:\nClient intends to join a new game."

func _on_peer_army_list_invalid():
	join_code_label.visible = false
	updates_label.text = "Match cancelled:\nClient army list was invalid!"

func _on_peer_rejected_list():
	join_code_label.visible = false
	updates_label.text = "Match cancelled:\nClient could not validate your army list!"

