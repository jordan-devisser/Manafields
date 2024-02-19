extends CanvasLayer

var join_code : String = ""
@onready var join_code_label = $List_Select_Panel/MarginContainer/CenterContainer/VBoxContainer/Join_Code_Label

@onready var updates_label = $List_Select_Panel/MarginContainer/CenterContainer/VBoxContainer/Updates_Label

func _ready():
	# Subscribe to signals from NetworkSettings
	NetworkSettings.creating_server.connect(self._on_creating_server)
	NetworkSettings.peer_discovered.connect(self._on_peer_discovered)
	NetworkSettings.performing_handshake.connect(self._on_performing_handshake)
	NetworkSettings.handshake_complete.connect(self._on_handshake_complete)
	
	NetworkSettings.create_game(MatchSettings.p1_army_list_basic)

func _process(delta):
	if NetworkSettings.room != null && join_code == "":
		join_code = str(NetworkSettings.room.id).substr(0, 5)
		show_join_code()

func show_join_code():
	join_code_label.text = "[center]" + join_code + "[/center]"

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_creating_server():
	updates_label.text = "Server created! Awaiting opponent..."

func _on_peer_discovered():
	updates_label.text = "Found an opponent! Awaiting handshake..."

func _on_performing_handshake():
	updates_label.text = "Performing handshake..."

func _on_handshake_complete():
	updates_label.text = "Handshake complete! Progressing to game..."
