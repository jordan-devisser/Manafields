extends Unit
class_name Hero_Unit

var is_general : bool

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, 
grid_xy : Vector2, unit_name : String, pretty_name : String, points_cost : int, hp_total : int, speed : int, 
armour : int, melee : Melee_Profile, shooting : Shooting_Profile, is_general : bool):
	super(player_index, instance_id, faction, hp_lost, grid_xy, unit_name,
	pretty_name, points_cost, hp_total, speed, armour, melee, shooting)
	self.is_general = is_general
