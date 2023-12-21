extends TextureButton

@onready var order_points_icon = get_node("Order_Points_Icon")
@onready var order_points_label = get_node("Order_Points_Cost")

@onready var morale_points_icon = get_node("Morale_Points_Icon")
@onready var morale_points_label = get_node("Morale_Points_Cost")

func _ready():
	order_points_icon.visible = false
	order_points_label.visible = false
	
	morale_points_icon.visible = false
	morale_points_label.visible = false

func update_confirm_button(order_points_cost : int, morale_points_cost : int):
	if order_points_cost <= 0:
		order_points_icon.visible = false
		order_points_label.visible = false
	else:
		order_points_icon.visible = true
		order_points_label.visible = true
		order_points_label.text = str(order_points_cost)
	
	if morale_points_cost <= 0:
		morale_points_icon.visible = false
		morale_points_label.visible = false
	else:
		morale_points_icon.visible = true
		morale_points_label.visible = true
		morale_points_label.text = str(morale_points_cost)
	
	
