extends Node2D

var current_health = null
@export var max_health : int

func _ready():
	current_health = max_health

func _process(delta):
	pass
	
func deal_damage(damage : int):
	if (current_health - damage) > 0:
		current_health -= damage
	else:
		current_health = 0 # !! TO-DO: BROADCAST DEATH

func give_healing(healing : int):
	if (current_health + healing) <= max_health:
		current_health += healing
	else:
		current_health = max_health

func set_health(amount : int):
	assert(amount <= max_health && amount >= 0, "Attempted to set invalid health value! Found: " + str(amount))
	current_health = amount

