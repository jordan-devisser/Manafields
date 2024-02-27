extends Node
class_name Player_Data

var player_index : int

var faction : String
var army_list : Army_List

var score : int
var morale : int
var general_dead : bool

var resigned : bool

var deployment_tray : Array # Array of Unit objects
var dead_unit_tray : Array # Array of Unit objects
var num_units : int # Increment for each unit in starting list, and also when adding e.g. Zombies during the game

var can_deploy : bool

var prio_result : int
var awaiting_prio : bool

func _init(player_index : int, army_list : Army_List):
	self.player_index = player_index
	self.army_list = army_list

	self.faction = self.army_list.faction

	self.score = 0
	self.morale = 0
	self.general_dead = false

	self.resigned = false

	self.deployment_tray = self.army_list.get_all_units().duplicate(true)
	self.dead_unit_tray = []
	self.num_units = self.army_list.get_all_units().size()

	self.can_deploy = true

	self.awaiting_prio = false
