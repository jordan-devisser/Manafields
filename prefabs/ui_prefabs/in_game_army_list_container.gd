extends PanelContainer

@onready var unit_item_prefab = preload("res://prefabs/ui_prefabs/unit_list_item.tscn")

@onready var general_container = $ScrollContainer/VBoxContainer/General_Container
@onready var heroes_container = $ScrollContainer/VBoxContainer/Heroes_Container
@onready var troops_container = $ScrollContainer/VBoxContainer/Troops_Container

@onready var points_label = $ScrollContainer/VBoxContainer/Points_Label

func set_list(list : Army_List):
	clear_containers()
	
	points_label.text = "Points: " + str(list.total_points) + " / " + str(Army_List.MAX_POINTS)
	
	var general = unit_item_prefab.instantiate()
	general.set_unit(list.general, 1)
	general_container.add_child(general)
	
	for hero in list.heroes:
		var prefab = unit_item_prefab.instantiate()
		prefab.set_unit(hero, 1)
		heroes_container.add_child(prefab)

	var num_infantry1 = 0
	var num_infantry2 = 0
	var num_infantry3 = 0
	
	var num_cavalry1 = 0
	var num_cavalry2 = 0
	var num_cavalry3 = 0
	
	var num_archers1 = 0
	var num_archers2 = 0
	var num_archers3 = 0
	
	for troop in list.troops:
		if troop is Infantry_Level1_Unit:
			num_infantry1 += 1
		elif troop is Infantry_Level2_Unit:
			num_infantry2 += 1
		elif troop is Infantry_Level3_Unit:
			num_infantry3 += 1
		
		elif troop is Cavalry_Level1_Unit:
			num_cavalry1 += 1
		elif troop is Cavalry_Level2_Unit:
			num_cavalry2 += 1
		elif troop is Cavalry_Level3_Unit:
			num_cavalry3 += 1
		
		elif troop is Archers_Level1_Unit:
			num_archers1 += 1
		elif troop is Archers_Level2_Unit:
			num_archers2 += 1
		elif troop is Archers_Level3_Unit:
			num_archers3 += 1

	if num_infantry1 > 0:
		var unit_prefab = Infantry_Level1_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_infantry1)
		unit_prefab.queue_free()
	
	if num_infantry2 > 0:
		var unit_prefab = Infantry_Level2_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_infantry2)
		unit_prefab.queue_free()
	
	if num_infantry3 > 0:
		var unit_prefab = Infantry_Level3_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_infantry3)
		unit_prefab.queue_free()
	
	if num_cavalry1 > 0:
		var unit_prefab = Cavalry_Level1_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_cavalry1)
		unit_prefab.queue_free()
	
	if num_cavalry2 > 0:
		var unit_prefab = Cavalry_Level2_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_cavalry2)
		unit_prefab.queue_free()
	
	if num_cavalry3 > 0:
		var unit_prefab = Cavalry_Level3_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_cavalry3)
		unit_prefab.queue_free()
	
	if num_archers1 > 0:
		var unit_prefab = Archers_Level1_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_archers1)
		unit_prefab.queue_free()
	
	if num_archers2 > 0:
		var unit_prefab = Archers_Level2_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_archers2)
		unit_prefab.queue_free()
	
	if num_archers3 > 0:
		var unit_prefab = Archers_Level3_Unit.new(0, "abc", list.faction, 0, Vector2(0,0))
		create_troop_entry(unit_prefab, num_archers3)
		unit_prefab.queue_free()

func create_troop_entry(unit_prefab : Unit, num : int):
	var prefab = unit_item_prefab.instantiate()
	prefab.set_unit(unit_prefab, num)
	troops_container.add_child(prefab)

func clear_containers():
	for node in general_container.get_children():
		node.queue_free()
	
	for node in heroes_container.get_children():
		node.queue_free()
	
	for node in troops_container.get_children():
		node.queue_free()
	pass
