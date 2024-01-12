extends Panel

signal close_log_pressed

@onready var container = get_node("MarginContainer/ScrollContainer/MarginContainer/VBoxContainer")




func _on_close_log_button_pressed():
	emit_signal("close_log_pressed")
