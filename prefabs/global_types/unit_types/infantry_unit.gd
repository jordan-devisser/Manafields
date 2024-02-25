extends Troops_Unit
class_name Infantry_Unit

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, 
grid_xy : Vector2, unit_name : String, pretty_name : String, points_cost : int, hp_total : int, speed : int, 
armour : int, melee : Melee_Profile, shooting : Shooting_Profile):
	super(player_index, instance_id, faction, hp_lost, grid_xy, unit_name,
	pretty_name, points_cost, hp_total, speed, armour, melee, shooting)
