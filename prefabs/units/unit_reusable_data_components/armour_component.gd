extends Node2D

@export var base_armour : int

func _ready():
	assert(base_armour in [2, 3, 4, 5, 6], "Armour value invalid. Expected 2,3,4,5,6. Got: " + str(base_armour))


