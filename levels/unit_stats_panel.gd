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
	
	match unit_data.unit_name:
		"warmaster":
			notes_label.text = "HEROIC ABILITY:\n\nPull an enemy unit (within 4) 2 squares towards this hero."
		"wizard":
			notes_label.text = "HEROIC ABILITY:\n\nPush all enemy units (within 4) back 2 squares."
		"drummer":
			notes_label.text = "HEROIC ABILITY:\n\nPick 2 friendly units (within 3) that are not adjacent to enemies to move 2 squares."
		"cleric":
			notes_label.text = "HEROIC ABILITY:\n\nPick 1 friendly unit (within 3) to fully heal. Cannot select self."
		"zombie":
			notes_label.text = "Zombie units can end their March Order moves adjacent to enemies. Zombies do not award Morale when they die."
		"infantry_level1":
			notes_label.text = "Infantry units can pick diagonally adjacent targets for Fight Orders.\n+1 Damage vs Cavalry"
		"infantry_level1":
			notes_label.text = "Infantry units can pick diagonally adjacent targets for Fight Orders.\n+1 Damage vs Cavalry"
		"infantry_level1":
			notes_label.text = "Infantry units can pick diagonally adjacent targets for Fight Orders.\n+1 Damage vs Cavalry"
		"cavalry_level1":
			notes_label.text = "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies)\n+1 Damage vs Archers"
		"cavalry_level2":
			notes_label.text = "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies)\n+1 Damage vs Archers"
		"cavalry_level3":
			notes_label.text = "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies)\n+1 Damage vs Archers"
		"archers_level1":
			notes_label.text = "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry"
		"archers_level2":
			notes_label.text = "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry"
		"archers_level3":
			notes_label.text = "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry"
	
	
