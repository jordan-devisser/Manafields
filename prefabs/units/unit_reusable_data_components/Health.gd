extends Node2D

var current_health = null
@export var max_health : int

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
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


