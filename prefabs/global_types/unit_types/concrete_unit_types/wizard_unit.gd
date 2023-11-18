extends Hero_Unit
class_name Wizard_Unit

const UNIT_NAME = "wizard"
const POINTS_COST = 20

const HP_TOTAL = 10
const SPEED = 3
const ARMOUR = 3

const MELEE_DICE_PER_HP = 1
const MELEE_TO_HIT = 6
const MELEE_DAMAGE = 2

const SHOOT_DICE_PER_HP = 1
const SHOOT_TO_HIT = 6
const SHOOT_DAMAGE = 5
const SHOOT_RANGE = 3

func _init(player_index : int, instance_id : String, faction : String, hp_lost : int, grid_xy : Vector2, is_general : bool):
	var melee = Melee_Profile.new(MELEE_DICE_PER_HP, MELEE_TO_HIT, MELEE_DAMAGE)
	var shooting = Shooting_Profile.new(SHOOT_DICE_PER_HP, SHOOT_TO_HIT, SHOOT_DAMAGE, SHOOT_RANGE)
	
	super(player_index, instance_id, faction, hp_lost, grid_xy,
	UNIT_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, shooting, is_general)
