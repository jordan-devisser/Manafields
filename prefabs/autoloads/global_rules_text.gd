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

const infantry_global = "(+1 Dmg vs Cavalry)\n\nInfantry units that moved earlier in the turn can select diagonal targets for Fight Orders.\n\nIf this unit was targeted by a Fight Order last turn, they receive a number (equal to Infantry level) of auto 6's To Hit this turn."
const cavalry_global = "(+1 Dmg vs Archers)\n\nCavalry units do Damage (equal to distance moved) if they finish a move in a straight line and end adjacent to an enemy. (They cannot begin the move adjacent to enemies)\n\nThey deal extra Damage (equal to Cavalry level) if there is a unit or terrain behind their target."
const archers_global = "(+1 Dmg vs Infantry)\n\nArchers units that have not moved this turn can receive a Shoot Order for 1 Order Point (instead of 2).\n\nIf this unit did not receive any orders on this turn or their previous turn, they receive a number (equal to Archers level) of auto 6's To Hit this turn."

const UNIT_ABILITIES = {
	"warmaster": "HEROIC ABILITY:\n\nPull an enemy unit (within 4) 3 squares towards this hero.",
	"wizard": "HEROIC ABILITY:\n\nPush all enemy units (within 5) back 3 squares.",
	"drummer": "HEROIC ABILITY:\n\nFriendly Troops (within 3) are healed for 2 HP, or 3 HP if they are adjacent to enemy units.",
	"cleric": "HEROIC ABILITY:\n\nPick 1 friendly unit (within 3) to fully heal. Cannot select self.",
	"zombie": "Zombie units can still receive their free Move Order if there are enemies within 4. Zombies do not award Morale when they die.",
	"infantry_level1": infantry_global,
	"infantry_level2": infantry_global,
	"infantry_level3": infantry_global,
	"cavalry_level1": cavalry_global,
	"cavalry_level2": cavalry_global,
	"cavalry_level3": cavalry_global,
	"archers_level1": archers_global,
	"archers_level2": archers_global,
	"archers_level3": archers_global,
}
