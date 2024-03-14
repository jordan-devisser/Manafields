extends Scenario_Data
class_name Scenario_Forest_Biome

var portals : Array = [] # 2x Vector2 objects, representing each side of the portal

func _init(player_0_deployment_rects : Array, player_1_deployment_rects : Array, objective_centre_squares : Array,
blocking_terrain_rects : Array, open_terrain_rects : Array, grid_width : int, grid_height : int, portals : Array):
    super(player_0_deployment_rects, player_1_deployment_rects, objective_centre_squares, blocking_terrain_rects, open_terrain_rects, grid_width, grid_height)

    self.portals = portals

func is_portal(square : Vector2):
    return square in portals

func get_destination(origin : Vector2):
    for portal in portals:
        if portal != origin:
            return portal


