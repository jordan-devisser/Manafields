extends VBoxContainer

@onready var empty_texture = preload("res://art/ui/small_empty_order_point_icon.png")
@onready var filled_texture = preload("res://art/ui/small_order_point_icon.png")

@onready var top = $OP_Top
@onready var middle = $OP_Middle
@onready var bottom = $OP_Bottom

func _ready():
	update_order_points(0)

func update_order_points(num_points : int):
	# Reset all
	top.texture = empty_texture
	middle.texture = empty_texture
	bottom.texture = empty_texture
	
	if num_points == 0:
		return
	
	if num_points > 0:
		bottom.texture = filled_texture
	
	if num_points > 1:
		middle.texture = filled_texture
	
	if num_points > 2:
		top.texture = filled_texture
	
