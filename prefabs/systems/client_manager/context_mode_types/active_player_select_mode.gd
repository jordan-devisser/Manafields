extends Context_Mode
class_name Active_Player_Select_Mode

var selected_unit : Unit = null

func unit_clicked(unit_data : Unit):
	# cleanup the current unit selection
	cleanup()
	
	# select the new unit, add the 
	selected_unit = unit_data
	grid_manager.update_selected_unit_highlight(unit_data.grid_xy)

func empty_square_clicked():
	pass

func pressed_confirm():
	pass

func pressed_cancel():
	pass

func ok_to_drag(unit_data : Unit):
	pass

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	pass

func cleanup():
	grid_manager.clear_selected_unit_highlight()
