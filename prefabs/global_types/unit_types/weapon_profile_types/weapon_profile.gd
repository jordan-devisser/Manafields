extends Node
class_name Weapon_Profile

var dice_per_hp : int
var to_hit : int
var damage : int

func _init(dice_per_hp : int, to_hit : int, damage : int):
	self.dice_per_hp = dice_per_hp
	self.to_hit = to_hit
	self.damage = damage
