extends Node2D

const HEROES = ['cleric', 'warmaster', 'drummer', 'wizard']
const TROOPS = []

var army_list = null

func set_army_list(list : Dictionary):
	army_list = list

func is_valid():
	if army_list == null:
		assert(army_list != null, "ERROR: The validator wasn't handed an army list!")
	
	# VALIDATE THE ARMY LIST
	
	# ensure all army list sections exist
	if !army_list.has('general'):
		print("Army list local validation: no dict key found for General. (IMPLEMENT USER NOTIFY & RETRY)")
		return false
	if !army_list.has('heroes'):
		print("Army list local validation: no dict key found for Heroes. (IMPLEMENT USER NOTIFY & RETRY)")
		return false
	if !army_list.has('troops'):
		print("Army list local validation: no dict key found for Troops. (IMPLEMENT USER NOTIFY & RETRY)")
		return false
	
	# check that general is a valid unit
	if !HEROES.has(army_list['general']):
		print("Army list local validation: chosen general does not appear in list of available heroes. (IMPLEMENT USER NOTIFY & RETRY)")
		print("Expected value in: " + str(HEROES) + " - Got: " + str(army_list['general']))
		return false
	
	# check that other heroes are valid units
	for hero in army_list['heroes']:
		if !HEROES.has(hero):
			print("Army list local validation: invalid hero found in heroes section of army list. (IMPLEMENT USER NOTIFY & RETRY)")
			print("Expected value in: " + str(HEROES) + " - Got: " + str(hero))
			return false
	
	# check that troops are valid units
	for troop in army_list['troops']:
		if !TROOPS.has(troop):
			print("Army list local validation: invalid troop unit found in army list. (IMPLEMENT USER NOTIFY & RETRY)")
			print("Expected value in: " + str(TROOPS) + " - Got: " + str(troop))
			return false
	
	
