extends Hero_Unit
class_name Warmaster_Unit

const UNIT_NAME = "warmaster"
const POINTS_COST = 15

const HP_TOTAL = 12
const SPEED = 3
const ARMOUR = 5

const MELEE_DICE_PER_HP = 1
const MELEE_TO_HIT = 4
const MELEE_DAMAGE = 3

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, grid_xy : Vector2, is_general : bool):
	var melee = Melee_Profile.new(MELEE_DICE_PER_HP, MELEE_TO_HIT, MELEE_DAMAGE)
	
	super(player_index, instance_id, faction, hp_lost, grid_xy,
	UNIT_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, null, is_general)
