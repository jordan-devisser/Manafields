extends Scenario_Data
class_name Scenario_Hell_Biome

const METEOR_DAMAGE = 4

var meteors : Array # Array of Array[Vector2], each contains a pair of Vectors for symmetrical meteors
var current_meteor_index : int = -1

var rng : RandomNumberGenerator

func _init(player_0_deployment_rects : Array, player_1_deployment_rects : Array, objective_centre_squares : Array,
blocking_terrain_rects : Array, open_terrain_rects : Array, grid_width : int, grid_height : int, meteors : Array):
	super(player_0_deployment_rects, player_1_deployment_rects, objective_centre_squares, blocking_terrain_rects, open_terrain_rects, grid_width, grid_height)

	self.rng = RandomNumberGenerator.new()
	rng.randomize()

	self.meteors = meteors
	randomize_meteors()

func randomize_meteors():
	var previous_meteor_index = current_meteor_index
	self.current_meteor_index = rng.randi_range(0, meteors.size() - 1)
	
	# Recursively call this until we get a different meteor than last time
	if current_meteor_index == previous_meteor_index:
		randomize_meteors()

func get_meteor_squares():
	# ASSUMES METEOR RADIUS IS 2

	var current_meteors = meteors[current_meteor_index] # Array containing 2x Vector 2 objects, representing the centre squares of the meteors
	var meteor_squares = []

	# Performed once for each of the two meteor coordinates
	for meteor in current_meteors:
		var x = meteor.x
		var y = meteor.y

		var north_w = Vector2(x - 1, y - 1)
		var north_1 = Vector2(x, y - 1)
		var north_2 = Vector2(x, y - 2)
		var north_e = Vector2(x + 1, y - 1)
		var east_1 = Vector2(x + 1, y)
		var east_2 = Vector2(x + 2, y)
		var south_e = Vector2(x + 1, y + 1)
		var south_1 = Vector2(x, y + 1)
		var south_2 = Vector2(x, y + 2)
		var south_w = Vector2(x - 1, y + 1)
		var west_1 = Vector2(x - 1, y)
		var west_2 = Vector2(x - 2, y)
		
		meteor_squares.append_array([meteor, north_w, north_1, north_2, north_e, east_1, east_2, south_e, south_1, south_2, south_w, west_1, west_2])
	
	return meteor_squares

