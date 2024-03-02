extends Cavalry_Unit
class_name Cavalry_Level2_Unit

const UNIT_NAME = "cavalry_level2"
const PRETTY_NAME = "Cavalry **"
const POINTS_COST = 35

const HP_TOTAL = 11
const SPEED = 4
const ARMOUR = 4

const MELEE_TO_HIT = 3
const MELEE_DAMAGE = 2

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, grid_xy : Vector2):
	var melee = Melee_Profile.new(MELEE_TO_HIT, MELEE_DAMAGE)
	
	super(player_index, instance_id, faction, hp_lost, grid_xy,
	UNIT_NAME, PRETTY_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, null)
