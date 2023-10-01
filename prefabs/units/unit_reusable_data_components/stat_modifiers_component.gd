extends Node2D

var bonus_to_hit : bool = false
var bonus_to_break : bool = false
var bonus_to_armour : bool = false

func give_bonus_to_hit():
	bonus_to_hit = true

func clear_bonus_to_hit():
	bonus_to_hit = false

func give_bonus_to_break():
	bonus_to_break = true

func clear_bonus_to_break():
	bonus_to_break = false
	
func give_bonus_to_armour():
	bonus_to_armour = true

func clear_bonus_to_armour():
	bonus_to_armour = false
