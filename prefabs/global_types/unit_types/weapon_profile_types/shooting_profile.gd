extends Weapon_Profile
class_name Shooting_Profile

var range : int

func _init(to_hit : int, damage : int, range : int):
	super(to_hit, damage)
	self.range = range
