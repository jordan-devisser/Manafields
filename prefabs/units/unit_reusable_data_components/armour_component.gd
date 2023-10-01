extends Node2D

@export var base_armour : int
var bonus_active : bool

func _ready():
	assert(base_armour in [2, 3, 4, 5, 6], "Armour value invalid. Expected 2,3,4,5,6. Got: " + str(base_armour))

func _process(delta):
	pass

func give_bonus():
	bonus_active = true

func clear_bonus():
	bonus_active = false
