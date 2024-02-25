extends Infantry_Unit
class_name Infantry_Level2_Unit

const UNIT_NAME = "infantry_level2"
const PRETTY_NAME = "Infantry **"
const POINTS_COST = 15

const HP_TOTAL = 12
const SPEED = 3
const ARMOUR = 4

const MELEE_TO_HIT = 4
const MELEE_DAMAGE = 2

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, grid_xy : Vector2):
	var melee = Melee_Profile.new(MELEE_TO_HIT, MELEE_DAMAGE)
	
	super(player_index, instance_id, faction, hp_lost, grid_xy,
	UNIT_NAME, PRETTY_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, null)
