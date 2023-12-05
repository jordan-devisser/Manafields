extends Troops_Unit
class_name Zombie_Unit

const UNIT_NAME = "zombie"
const FACTION = "undead"
const POINTS_COST = 1000

const HP_TOTAL = 2
const SPEED = 2
const ARMOUR = 2

const MELEE_DICE_PER_HP = 1
const MELEE_TO_HIT = 4
const MELEE_DAMAGE = 2

func _init(player_index : int, instance_id : String, hp_lost : int, grid_xy : Vector2):
	var melee = Melee_Profile.new(MELEE_DICE_PER_HP, MELEE_TO_HIT, MELEE_DAMAGE)
	
	super(player_index, instance_id, FACTION, hp_lost, grid_xy,
	UNIT_NAME, POINTS_COST, HP_TOTAL, SPEED, ARMOUR, melee, null)
