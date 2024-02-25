extends VBoxContainer

signal pressed_cancel
signal pressed_confirm

@onready var combat_type_label = get_node("Panel/MarginContainer/VBoxContainer/Order_Type_Label")

@onready var attacker_sprite = get_node("Panel/MarginContainer/VBoxContainer/HBoxContainer/Attacker_Sprite")
@onready var target_sprite = get_node("Panel/MarginContainer/VBoxContainer/HBoxContainer/Target_Sprite")

@onready var num_dice_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/Num_Dice_Label")
@onready var to_hit_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/To_Hit_Label")
@onready var to_break_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/To_Break_Label")
@onready var damage_label = get_node("Panel/MarginContainer/VBoxContainer/GridContainer/Damage_Label")
@onready var average_damage_label = get_node("Panel/MarginContainer/VBoxContainer/Average_Damage_Label")

@onready var order_points_icon = get_node("HBoxContainer/Confirm_Button/Order_Points_Icon")
@onready var order_points_label = get_node("HBoxContainer/Confirm_Button/Order_Points_Cost")

func init_summary(combat_type : String, order_cost : int, attacker_name : String, attacker_faction : String, target_name : String, target_faction : String, num_dice : int, to_hit_target : int, to_break_target : int, damage : int):
	# Set the combat type label
	if combat_type == "Fight Order":
		combat_type_label.text = "FIGHT ORDER"
	elif combat_type == "Shoot Order":
		combat_type_label.text = "SHOOT ORDER"
	else:
		assert(false, "ERROR - Attempted to create combat summary, but unknown order type was passed.")
	
	# Set the sprite for the attacker
	attacker_sprite.texture = GlobalTextures.STATIC_TEXTURES[attacker_faction][attacker_name]
	
	# Set the sprite for the target
	target_sprite.texture = GlobalTextures.STATIC_TEXTURES[target_faction][target_name]
	
	# Set the num dice
	num_dice_label.text = "x" + str(num_dice)
	
	# Set the To Hit target
	to_hit_label.text = str(to_hit_target) + "+"
	
	# Set the To Break target
	to_break_label.text = str(to_break_target) + "+"
	
	# Set the damage per dice
	damage_label.text = str(damage) + "x"
	
	# Set the average damage
	#( HP * ((7 - TOHIT) / 6) * ((7 - ARMOUR) / 6) ) * DMG
	var avg_damage = ( num_dice * ((7 - to_hit_target) / 6.0) * ((7 - to_break_target) / 6.0) ) * damage
	average_damage_label.text = "Average Damage: " + str(floor(avg_damage)) # Floor for average whole result
	
	# Set the order cost
	if order_cost <= 0:
		order_points_icon.visible = false
		order_points_label.visible = false
	else:
		order_points_icon.visible = true
		order_points_label.visible = true
		order_points_label.text = str(order_cost)

func _on_confirm_button_pressed():
	emit_signal("pressed_confirm")

func _on_cancel_button_pressed():
	emit_signal("pressed_cancel")
