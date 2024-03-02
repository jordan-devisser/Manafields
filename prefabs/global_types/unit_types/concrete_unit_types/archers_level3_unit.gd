extends Archers_Unit
class_name Archers_Level3_Unit

const UNIT_NAME = "archers_level3"
const PRETTY_NAME = "Archers ***"
const POINTS_COST = 55

const HP_TOTAL = 12
const SPEED = 3
const ARMOUR = 3

const MELEE_TO_HIT = 6
const MELEE_DAMAGE = 2

const SHOOT_TO_HIT = 3
const SHOOT_DAMAGE = 2
const SHOOT_RANGE = 7

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, grid_xy : Vector2):
	var melee = Melee_Profile.new(MELEE_TO_HIT, MELEE_DAMAGE)
	var shooting = Shooting_Profile.new(SHOOT_TO_HIT, SHOOT_DAMAGE, SHOOT_RANGE)
	
	super(player_index, instance_id, faction, hp_lost, grid_xy,
	UNIT_NAME, PRETTY_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, shooting)
