extends Node
class_name Unit

var player_index : int
var instance_id : String
var faction : String

var hp_lost : int
var grid_xy : Vector2

var unit_name : String
var pretty_name : String
var points_cost : int

var hp_total : int
var speed : int
var armour : int

var melee : Melee_Profile = null
var shooting : Shooting_Profile = null

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, 
grid_xy : Vector2, unit_name : String, pretty_name : String, points_cost : int, hp_total : int, speed : int, 
armour : int, melee : Melee_Profile, shooting : Shooting_Profile):
		self.player_index = player_index
		self.instance_id = instance_id
		self.faction = faction
		
		self.hp_lost = hp_lost
		self.grid_xy = grid_xy
		
		self.unit_name = unit_name
		self.pretty_name = pretty_name
		self.points_cost = points_cost
		
		self.hp_total = hp_total
		self.speed = speed
		self.armour = armour
		
		self.melee = melee
		self.shooting = shooting
