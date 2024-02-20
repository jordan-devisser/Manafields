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
	
	NetworkSettings.create_game(MatchSettings.p1_army_list_basic)
	
	join_code_label.visible = false
	updates_label.text = "Creating server..."

func _process(delta):
	if NetworkSettings.room != null && join_code == "":
		join_code = str(NetworkSettings.room.id).substr(0, 5)
		start_join_code_timer()

func start_join_code_timer():
	# Do not show the join code right away - give the server a few seconds to intialise
	var timer = Timer.new()
	timer.wait_time = 5.0
	timer.one_shot = true
	timer.autostart = true
	timer.connect("timeout", Callable(self.show_join_code))
	self.add_child(timer)

func show_join_code():
	join_code_label.text = "[center]" + join_code + "[/center]"
	join_code_label.visible = true
	_on_creating_server()
	

func _on_back_button_pressed():
	NetworkSettings.cancel_networking()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_creating_server():
	updates_label.text = "Server created! Awaiting opponent..."

func _on_peer_discovered():
	updates_label.text = "Found an opponent! Awaiting handshake..."

func _on_handshake_sent():
	updates_label.text = "Sending handshake..."

func _on_handshake_received():
	updates_label.text = "Handshake received!"

func _on_client_version_mismatch():
	updates_label.text = "Match cancelled: Client versions did not match!"
	NetworkSettings.cancel_networking()
