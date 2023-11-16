extends Unit_State_Event
class_name Unit_Moved_Event

var start_pos : Vector2
var end_pos : Vector2

func _init(unit_instance_id : String, start_pos : Vector2, end_pos : Vector2):
	super(unit_instance_id)
	self.start_pos = start_pos
	self.end_pos = end_pos
