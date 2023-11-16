extends Weapon_Profile
class_name Shooting_Profile

var range : int

func _init(dice_per_hp : int, to_hit : int, damage : int, range : int):
	super(dice_per_hp, to_hit, damage)
	self.range = range
