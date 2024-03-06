extends Node

const FACTION_RULES = {
	"humans": {
		"passive": "Troops that are adjacent to allies gain +1 Damage in melee.",
		"ability": "Each Human unit counts as 2 when determining control of objectives this turn."
	},
	"elves": {
		"passive": "Non-Cavalry units that receive a Fight Order can immediately receive a Move Order for 0 OP if they are still adjacent (including diagonally) to enemies.",
		"ability": "Pick 3 units, teleport them to any objective square."
	},
	"orcs": {
		"passive": "During Fight Orders, injured Troops add 5 to the number of dice they roll (to a maximum of their total HP).",
		"ability": "The first 3 Fight Orders issued this turn cost 0 OP."
	},
	"undead": {
		"passive": "Whenever an enemy non-Zombie unit dies within 4 squares of an Undead Hero, it returns as a Zombie.",
		"ability": "The first 3 March Orders issued this turn cost 0 OP and 0 Morale."
	}
}
