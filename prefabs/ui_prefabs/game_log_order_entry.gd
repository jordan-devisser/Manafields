extends PanelContainer
class_name Game_Log_Order_Entry

@onready var order_name_label = $VBoxContainer/HBoxContainer/MarginContainer/Order_Name_Label

@onready var order_points_icon = $VBoxContainer/HBoxContainer/Order_Point_Icon
@onready var order_points_label = $VBoxContainer/HBoxContainer/Order_Point_Icon/Order_Points_Cost

@onready var morale_points_icon = $VBoxContainer/HBoxContainer/Morale_Point_Icon
@onready var morale_points_label = $VBoxContainer/HBoxContainer/Morale_Point_Icon/Morale_Points_Cost

@onready var order_description_label = $VBoxContainer/Order_Description_Label

func setup(order : Order_Type):
	order_description_label.text = order.summarise()
	
	if order is Move_Order:
		order_name_label.text = "MOVE ORDER"
	elif order is Fight_Order:
		order_name_label.text = "FIGHT ORDER"
	elif order is Shoot_Order:
		order_name_label.text = "SHOOT ORDER"
	elif order is Ability_Order:
		order_name_label.text = "HEROIC ORDER"
	elif order is March_Order:
		order_name_label.text = "MARCH ORDER"
	elif order is Faction_Order:
		order_name_label.text = "FACTION ORDER"
	
	if order.cost > 0:
		order_points_label.text = str(order.cost)
	else:
		order_points_label.text = ""
		order_points_icon.modulate.a = 0.6
	
	if order is Multi_Cost_Order:
		if order.morale_cost > 0:
			morale_points_label.text = str(order.morale_cost)
		else:
			morale_points_label.text = ""
			morale_points_icon.modulate.a = 0.6
	else:
		morale_points_label.text = ""
		morale_points_icon.modulate.a = 0.6
		
	
	
