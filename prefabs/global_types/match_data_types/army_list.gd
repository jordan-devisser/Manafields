extends Node
class_name Army_List

# VALIDATOR CONSTANTS (vars, because Godot lacks static constants)
static var MAX_POINTS = 450
static var MAX_HEROES = 2 # Does not include the General
static var MIN_INFANTRY = 4

var player_index : int = -1
var faction : String

var total_points : int = 0

var general : Hero_Unit
var heroes : Array = [] # Array of Hero_Unit objects
var troops : Array = [] # Array of Troops_Units

func _init(player_index : int, faction : String, general : Hero_Unit, heroes : Array, troops : Array):
	self.player_index = player_index
	self.faction = faction

	self.general = general
	self.heroes = heroes
	self.troops = troops
	
	total_points += general.points_cost
	
	for hero in heroes:
		total_points += hero.points_cost
	
	for troop in troops:
		total_points += troop.points_cost

func get_all_units():
	var units = []
	units.append(general)
	
	for hero in heroes:
		units.append(hero)
	
	for troop in troops:
		units.append(troop)
	
	return units
