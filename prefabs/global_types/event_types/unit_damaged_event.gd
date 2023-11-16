extends Unit_State_Event
class_name Unit_Damaged_Event

var damage_amount : int

func _init(unit_instance_id : String, damage_amount : int):
	super(unit_instance_id)
	self.damage_amount = damage_amount
