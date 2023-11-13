extends Node
class_name Unit

# INSTANCE DETAILS
var instance_id : String
var player_index : int
var is_general : bool

# STATE
var buff_to_hit : bool = false
var buff_to_break : bool = false
var buff_to_armour : bool = false
var hp_lost : int = 0
var grid_xy : Vector2

# UNIT TYPE CONSTANTS
var unit_name : String
var is_hero : bool
var points_cost : int
var hp : int
var armour : int
var speed : int
var melee_dice_per_hp : int
var melee_to_hit : int
var melee_damage : int
var shooting_range : int
var shooting_dice_per_hp : int
var shooting_to_hit : int
var shooting_damage : int
var ability : String

func set_instance_details(instance_id : String, player_index : int, is_general : bool):
	self.instance_id = instance_id
	self.player_index = player_index
	self.is_general = is_general

func set_state(buff_to_hit : bool, buff_to_break : bool, buff_to_armour : bool, hp_lost : int):
	self.buff_to_hit = buff_to_hit
	self.buff_to_break = buff_to_break
	self.buff_to_armour = buff_to_armour
	self.hp_lost = hp_lost

func set_unit_type(unit_name_string : String):
	if unit_name_string == 'infantry':
		unit_name = 'infantry'
		is_hero = false
		points_cost = 5
		hp = 12
		armour = 4
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 4
		melee_damage = 2
		shooting_range = -1
		shooting_dice_per_hp = -1
		shooting_to_hit = -1
		shooting_damage = -1
		ability = ""
	if unit_name_string == 'cavalry':
		unit_name = 'cavalry'
		is_hero = false
		points_cost = 10
		hp = 10
		armour = 4
		speed = 4
		melee_dice_per_hp = 1
		melee_to_hit = 4
		melee_damage = 2
		shooting_range = -1
		shooting_dice_per_hp = -1
		shooting_to_hit = -1
		shooting_damage = -1
		ability = ""
	if unit_name_string == 'archers':
		unit_name = 'archers'
		is_hero = false
		points_cost = 15
		hp = 8
		armour = 3
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 6
		melee_damage = 2
		shooting_range = 6
		shooting_dice_per_hp = 2
		shooting_to_hit = 5
		shooting_damage = 2
		ability = ""
	if unit_name_string == 'warmaster':
		unit_name = 'warmaster'
		is_hero = true
		points_cost = 20
		hp = 12
		armour = 5
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 4
		melee_damage = 3
		shooting_range = -1
		shooting_dice_per_hp = -1
		shooting_to_hit = -1
		shooting_damage = -1
		ability = "buff_to_hit"
	if unit_name_string == 'wizard':
		unit_name = 'wizard'
		is_hero = true
		points_cost = 20
		hp = 8
		armour = 3
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 6
		melee_damage = 2
		shooting_range = 3
		shooting_dice_per_hp = 1
		shooting_to_hit = 6
		shooting_damage = 6
		ability = "buff_to_armour"
	if unit_name_string == 'cleric':
		unit_name = 'cleric'
		is_hero = true
		points_cost = 20
		hp = 10
		armour = 3
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 4
		melee_damage = 2
		shooting_range = -1
		shooting_dice_per_hp = -1
		shooting_to_hit = -1
		shooting_damage = -1
		ability = "heal_3"
	if unit_name_string == 'drummer':
		unit_name = 'drummer'
		is_hero = true
		points_cost = 20
		hp = 10
		armour = 4
		speed = 3
		melee_dice_per_hp = 1
		melee_to_hit = 5
		melee_damage = 3
		shooting_range = -1
		shooting_dice_per_hp = -1
		shooting_to_hit = -1
		shooting_damage = -1
		ability = "buff_to_break"




