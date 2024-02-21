extends Panel

signal close_log_pressed

@onready var container = get_node("MarginContainer/ScrollContainer/MarginContainer/VBoxContainer")

@onready var turn_prefab = preload("res://prefabs/ui_prefabs/game_log_turn_entry.tscn")

func update_game_log(game_summary : Array):
	for node in container.get_children():
		node.queue_free()
	
	var second_player_index : int = -1
	if game_summary.size() > 0:
		second_player_index = 1 - game_summary[0].player_index
	
	var turn_count : int = 1
	for turn in game_summary:
		var new_prefab = turn_prefab.instantiate()
		container.add_child(new_prefab)
		new_prefab.setup(turn_count, turn)
		
		if turn.player_index == second_player_index:
			turn_count += 1

func _on_close_log_button_pressed():
	emit_signal("close_log_pressed")
