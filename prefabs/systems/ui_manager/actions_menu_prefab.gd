extends ItemList

var can_move : bool = false
var can_fight : bool = false
var can_shoot : bool = false
var can_ability : bool = false

func init_actions_menu(can_move : bool, can_fight : bool, can_shoot : bool, can_ability : bool):
	self.can_move = can_move
	self.can_fight = can_fight
	self.can_shoot = can_shoot
	self.can_ability = can_ability
	build_menu()
	
func build_menu():
	clear()
	
	add_item("MOVE", null, true)
	set_item_disabled(0, can_move)
	
	add_item("FIGHT", null, true)
	set_item_disabled(1, can_fight)
	
	add_item("SHOOT", null, true)
	set_item_disabled(2, can_shoot)
	
	add_item("ABILITY", null, true)
	set_item_disabled(3, can_ability)

