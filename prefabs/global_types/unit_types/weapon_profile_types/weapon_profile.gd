extends Node
class_name Weapon_Profile

var to_hit : int
var damage : int

func _init(to_hit : int, damage : int):
	self.to_hit = to_hit
	self.damage = damage
