extends PanelContainer
class_name Game_Log_Turn_Entry

@onready var turn_title = $MarginContainer/VBoxContainer/Turn_Title_Label
@onready var score_label = $MarginContainer/VBoxContainer/Score_Label

@onready var order_container = $MarginContainer/VBoxContainer/Order_Container

@onready var order_prefab = preload("res://prefabs/ui_prefabs/game_log_order_entry.tscn")

func setup(turn_num : int, turn : Turn):
	turn_title.text = "PLAYER " + str(turn.player_index + 1) + " - TURN " + str(turn_num)
	
	if turn.turn_complete == true:
		score_label.text = "SCORE: +" + str(turn.turn_score)
	else:
		score_label.text = "(IN PROGRESS)"
	
	for order in turn.orders:
		var prefab = order_prefab.instantiate()
		order_container.add_child(prefab)
		prefab.setup(order)
