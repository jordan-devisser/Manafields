extends Context_Mode
class_name Undead_Faction_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

func unit_clicked(unit_data : Unit, coords : Vector2):
	assert(false, "ERROR - You have not implemented this method yet!")

func empty_square_clicked(grid_xy : Vector2):
	assert(false, "ERROR - You have not implemented this method yet!")

func pressed_confirm():
	assert(false, "ERROR - You have not implemented this method yet!")

func pressed_cancel():
	assert(false, "ERROR - You have not implemented this method yet!")

func ok_to_drag(unit_data : Unit):
	assert(false, "ERROR - You have not implemented this method yet!")

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	assert(false, "ERROR - You have not implemented this method yet!")

func cleanup():
	assert(false, "ERROR - You have not implemented this method yet!")
