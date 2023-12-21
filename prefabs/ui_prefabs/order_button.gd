extends TextureButton

@export var order_name : String
@onready var name_label = get_node("Order_Name_Label")

@onready var order_points_icon = get_node("Order_Points_Icon")
@onready var order_points_cost = get_node("Order_Points_Cost")

@onready var morale_points_icon = get_node("Morale_Points_Icon")
@onready var morale_points_cost = get_node("Morale_Points_Cost")

func _ready():
	name_label.text = order_name

func set_order_button(op_cost : int, morale_cost : int, enabled : bool):
	if op_cost <= 0:
		order_points_icon.visible = false
		order_points_cost.visible = false
	else:
		order_points_icon.visible = true
		order_points_cost.visible = true
		order_points_cost.text = str(op_cost)
	
	if morale_cost <= 0:
		morale_points_icon.visible = false
		morale_points_cost.visible = false
	else:
		morale_points_icon.visible = true
		morale_points_cost.visible = true
		morale_points_cost.text = str(morale_cost)
	
	self.disabled = !enabled
	if !enabled:
		self.modulate.a = 0.6
	else:
		self.modulate.a = 1
