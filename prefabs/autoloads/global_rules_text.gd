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
		"passive": "During Fight Orders, injured Troops add 7 to the number of dice they roll (to a maximum of their total HP).",
		"ability": "The first 3 Fight Orders issued this turn cost 0 OP."
	},
	"undead": {
		"passive": "Whenever an enemy non-Zombie unit dies within 5 squares of an Undead Hero, it returns as a Zombie.",
		"ability": "Pick 3 Zombie units, they are each destroyed and deal 3 Damage to all adjacent units (friend or foe)."
	}
}

const UNIT_ABILITIES = {
	"warmaster": "HEROIC ABILITY:\n\nPull an enemy unit (within 4) 3 squares towards this hero.",
	"wizard": "HEROIC ABILITY:\n\nPush all enemy units (within 4) back 2 squares.",
	"drummer": "HEROIC ABILITY:\n\nFriendly Troops (within 3) are healed for 2 HP, or 3 HP if they are adjacent to enemy units.",
	"cleric": "HEROIC ABILITY:\n\nPick 1 friendly unit (within 3) to fully heal. Cannot select self.",
	"zombie": "Zombie units can still receive their free Move Order if there are enemies within 4. Zombies do not award Morale when they die.",
	"infantry_level1": "Infantry units that are targeted by a Fight Order deal damage back to their attacker.\n+1 Damage vs Cavalry",
	"infantry_level2": "Infantry units that are targeted by a Fight Order deal damage back to their attacker.\n+1 Damage vs Cavalry",
	"infantry_level3": "Infantry units that are targeted by a Fight Order deal damage back to their attacker.\n+1 Damage vs Cavalry",
	"cavalry_level1": "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies) They deal extra damage if there is a unit or terrain behind their target.\n+1 Damage vs Archers",
	"cavalry_level2": "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies) They deal extra damage if there is a unit or terrain behind their target.\n+1 Damage vs Archers",
	"cavalry_level3": "Cavalry units do damage if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies) They deal extra damage if there is a unit or terrain behind their target.\n+1 Damage vs Archers",
	"archers_level1": "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry",
	"archers_level2": "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry",
	"archers_level3": "Archers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n+1 Damage vs Infantry"
}
