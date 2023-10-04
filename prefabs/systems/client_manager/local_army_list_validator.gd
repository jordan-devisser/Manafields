extends Node2D

const HEROES = ['cleric', 'warmaster', 'drummer', 'wizard']
const TROOPS = ['infantry', 'cavalry', 'archers']

const MAX_HEROES = 3 # does not include the General
const MIN_INFANTRY = 4

const POINTS_MAX = 150
const POINTS_VALUES = {
	'infantry': 5,
	'cavalry': 10,
	'archers': 15,
	'cleric': 20,
	'warmaster': 20,
	'drummer': 20,
	'wizard': 20
}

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
	
	# confirm that there is only one unit assigned as the general
	if !(army_list['general'] is String):
		print("Expected a single string representing the general. (IMPLEMENT USER NOTIFY & RETRY)")
		print("Expected value in: " + str(HEROES) + " - Got: " + str(army_list['general']))
		return false

	# check that general is a valid Hero unit
	if !HEROES.has(army_list['general']):
		print("Army list local validation: chosen general does not appear in list of available heroes. (IMPLEMENT USER NOTIFY & RETRY)")
		print("Expected value in: " + str(HEROES) + " - Got: " + str(army_list['general']))
		return false

	# confirm that the Heroes entry is an array
	if !(army_list['heroes'] is Array):
		print("Expected an array as the value for key 'heroes' (IMPLEMENT USER NOTIFY & RETRY)")
		return false

	# check that other heroes are valid units
	for hero in army_list['heroes']:
		if !HEROES.has(hero):
			print("Army list local validation: invalid hero found in heroes section of army list. (IMPLEMENT USER NOTIFY & RETRY)")
			print("Expected value in: " + str(HEROES) + " - Got: " + str(hero))
			return false

	# check that the number of non-General heroes does not exceed maximum
	if army_list['heroes'].size() > MAX_HEROES:
		print('Number of non-general heroes exceeds maximum! (IMPLEMENT USER NOTIFY & RETRY)')
		return false

	# confirm that the Troops entry is an array
	if !(army_list['troops'] is Array):
		print("Expected an array as the value for key 'troops' (IMPLEMENT USER NOTIFY & RETRY)")
		return false

	# check that troops are valid units
	for troop in army_list['troops']:
		if !TROOPS.has(troop):
			print("Army list local validation: invalid troop unit found in army list. (IMPLEMENT USER NOTIFY & RETRY)")
			print("Expected value in: " + str(TROOPS) + " - Got: " + str(troop))
			return false
	
	# check that minimum number of Infantry units has been met
	if army_list['troops'].count('infantry') < MIN_INFANTRY:
		print("List needs a minimum of " + str(MIN_INFANTRY) + " infantry units! (IMPLEMENT USER NOTIFY & RETRY)")
		return false
	
	# confirm that list does not exceed maximum points spend
	var points_total = 0
	
	points_total += POINTS_VALUES[army_list['general']]
	
	for hero in army_list['heroes']:
		points_total += POINTS_VALUES[hero]
	
	for troop in army_list['troops']:
		points_total += POINTS_VALUES[troop]
	
	if points_total <= POINTS_MAX:
		print("ARMY LIST PASSED LOCAL VALIDATION. Details:")
		print("General: " + army_list['general'])
		print("Heroes: " + str(army_list['heroes']))
		print("Troops: " + str(army_list['troops']))
		print("Points: " + str(points_total) + " / " + str(POINTS_MAX))
		return true
	elif points_total > POINTS_MAX:
		print("Army list is above points cost! Expected <= " + str(POINTS_MAX) + ", Got: " + str(points_total) + " (IMPLEMENT USER NOTIFY & RETRY)")
		return false
	elif points_total <= 0:
		assert(false, "ERROR: Army list evaluated to " + str(points_total) + " inexplicably!")
