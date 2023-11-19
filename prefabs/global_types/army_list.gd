extends Node
class_name Army_List

var player_index : int = -1
var faction : String

var total_points : int

var general : Hero_Unit
var heroes : Array = [] # Array of Hero_Unit objects
var troops : Array = [] # Array of Troops_Units

const MAX_HEROES = 4 # Should be 3, testing only
const MIN_INFANTRY = 4
const MAX_POINTS = 300

func _init(player_index : int, faction : String, general : Hero_Unit, heroes : Array, troops : Array):
	self.player_index = player_index
	self.faction = faction

	self.general = general
	self.heroes = heroes
	self.troops = troops
	
	# TO-DO: Write validation, and calculate total points

func validate():
	assert(false, "Army_List: Attempted to validate army list, but method body has not been implemented!")

func get_all_units():
	var units = []
	units.append(general)
	
	for hero in heroes:
		units.append(hero)
	
	for troop in troops:
		units.append(troop)
	
	return units
