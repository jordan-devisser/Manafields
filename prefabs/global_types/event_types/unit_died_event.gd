extends Unit_State_Event
class_name Unit_Died_Event

var died_pos : Vector2

func _init(unit_instance_id : String, died_pos : Vector2):
	super(unit_instance_id)
	self.died_pos = died_pos
