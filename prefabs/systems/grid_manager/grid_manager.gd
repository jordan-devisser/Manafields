extends TileMap

@onready var grid_query = get_node("Grid_Query_Utility")
@onready var terrain_container = get_node("Terrain_Container")

@onready var terrain_placeholder_prefab = preload("res://prefabs/terrain/terrain_placeholder.tscn")

func _process(delta):
	# DEBUG!!! BOARD TOP-LEFT IS NOT 0,0 YET
	var mouse_xy = get_global_mouse_position()
	var x = floor(mouse_xy.x / cell_quadrant_size)
	var y = floor(mouse_xy.y / cell_quadrant_size)
	print(str(Vector2(x,y)))
	pass

# build game board when match data is first initialised
func _on_event_bus_init_state_ready(init_state):
	create_terrain(init_state['grid_array'])

func create_terrain(grid : Array):
	for x in range(grid.size()):
		for y in range(grid[x].size()):
			if grid[x][y] is String:
				if grid[x][y] == 'x':
					var terrain = terrain_placeholder_prefab.instantiate()
					terrain_container.add_child(terrain)
					terrain.global_position = Vector2(x,y)
					#grid_query.snap_node_to_grid(terrain)
					print("Added a terrain piece to " + str(Vector2(x,y)))
				
