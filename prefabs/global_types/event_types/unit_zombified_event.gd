extends Unit_State_Event
class_name Unit_Zombified_Event

var zombie_instance_id : String

func _init(dead_unit_instance_id : String, zombie_instance_id : String):
	super(unit_instance_id)
	self.zombie_instance_id = zombie_instance_id
