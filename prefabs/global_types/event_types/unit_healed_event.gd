extends Unit_State_Event
class_name Unit_Healed_Event

var healing_amount : int

func _init(unit_instance_id : String, healing_amount : int):
	super(unit_instance_id)
	self.healing_amount = healing_amount
