extends NinePatchRect

@onready var name_label = get_node("MarginContainer/VBoxContainer/Unit_Name_Container/Unit_Name_Label")
@onready var points_label = get_node("MarginContainer/VBoxContainer/Unit_Name_Container/Unit_Points_Label")

@onready var unit_sprite = get_node("MarginContainer/VBoxContainer/Unit_Icons_Container/Unit_Sprite")
@onready var hp_label = get_node("MarginContainer/VBoxContainer/Unit_Icons_Container/GridContainer/Unit_HP_Label")
@onready var armour_label = get_node("MarginContainer/VBoxContainer/Unit_Icons_Container/GridContainer/Unit_Armour_Label")
@onready var speed_label = get_node("MarginContainer/VBoxContainer/Unit_Icons_Container/GridContainer/Unit_Speed_Label")

@onready var melee_label = get_node("MarginContainer/VBoxContainer/HBoxContainer/Melee_Container/Unit_Melee_Label")
@onready var shooting_label = get_node("MarginContainer/VBoxContainer/HBoxContainer/Shooting_Container/Unit_Shooting_Label")
@onready var notes_label = get_node("MarginContainer/VBoxContainer/Notes_Container/Unit_Notes_Label")

func populate_stats_panel(unit_data : Unit):
	name_label.text = unit_data.pretty_name
	points_label.text = "(" + str(unit_data.points_cost) + ")"
	
	unit_sprite.texture = GlobalTextures.STATIC_TEXTURES[unit_data.faction][unit_data.unit_name]
	if unit_data.hp_lost > 0:
		hp_label.text = str(unit_data.hp_total - unit_data.hp_lost) + " / " + str(unit_data.hp_total)
	else:
		hp_label.text = str(unit_data.hp_total)
	armour_label.text = str(unit_data.armour) + "+"
	speed_label.text = str(unit_data.speed)
	
	melee_label.text = "To Hit: " + str(unit_data.melee.to_hit) + "\nDamage: " + str(unit_data.melee.damage)
	
	if unit_data.shooting != null:
		shooting_label.text = "To Hit: " + str(unit_data.shooting.to_hit) + "\nDamage: " + str(unit_data.shooting.damage) + "\nRange: " + str(unit_data.shooting.range)
	else:
		shooting_label.text = "(none)"
	
	notes_label.text = GlobalRulesText.UNIT_ABILITIES[unit_data.unit_name]
	
