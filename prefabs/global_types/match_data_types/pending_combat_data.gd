extends Node
class_name Pending_Combat_Data

var attacking_player_id : int

var attacker_instance_id : String
var target_instance_id : String

var buff_to_hit : bool
var buff_to_break : bool
var buff_to_armour : bool

var to_hit_target : int
var to_break_target : int
var damage_per_dice : int

var to_hit_results : Array # Array of integers 1-6
var to_break_results : Array # Array of integers 1-6
var total_damage : int

var num_auto_6_to_hit : int
var num_auto_6_to_break : int

func _init(attacking_player_id : int, attacker_instance_id : String, target_instance_id : String,
buff_to_hit : bool, buff_to_break : bool, buff_to_armour : bool,
to_hit_target : int, to_break_target : int, damage_per_dice : int, to_hit_results : Array, to_break_results : Array,
total_damage : int, num_auto_6_to_hit : int, num_auto_6_to_break : int):
	self.attacking_player_id = attacking_player_id
	
	self.attacker_instance_id = attacker_instance_id
	self.target_instance_id = target_instance_id
	
	self.buff_to_hit = buff_to_hit
	self.buff_to_break = buff_to_break
	self.buff_to_armour = buff_to_armour
	
	self.to_hit_target = to_hit_target
	self.to_break_target = to_break_target
	self.damage_per_dice = damage_per_dice
	
	self.to_hit_results = to_hit_results
	self.to_break_results = to_break_results
	self.total_damage = total_damage

	self.num_auto_6_to_hit = num_auto_6_to_hit
	self.num_auto_6_to_break = num_auto_6_to_break

