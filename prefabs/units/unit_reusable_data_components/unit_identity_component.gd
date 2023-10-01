extends Node2D

@export var UNIT_NAME : String = "ERROR:UNIT_NOT_NAMED"
var unique_ID = null
var is_general : bool = false

func _ready():
	assert(UNIT_NAME != "ERROR:UNIT_NOT_NAMED", "Please give all units a name in the export!")

func set_is_general(value : bool):
	is_general = value

func set_unique_ID(id):
	unique_ID = id


