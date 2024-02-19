extends Unit_State_Event
class_name Unit_Fought_Event

var target_pos : Vector2

func _init(unit_instance_id : String, target_pos : Vector2):
	super(unit_instance_id)
	self.target_pos = target_pos
