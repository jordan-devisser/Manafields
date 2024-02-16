extends RefCounted
class_name Match_State_Serialiser

# TOP-LEVEL SERIALISATION / DESERIALISATION

static func match_state_to_dict(state : Match_State) -> Dictionary:
    var output = {}
    output["custom_class"] = "Match_State"

    output["is_deploy_loop"] = state.is_deploy_loop as bool
    output["is_priority"] = state.is_priority as bool
    output["is_game_loop"] = state.is_game_loop as bool
    output["is_game_over"] = state.is_game_over as bool

    if state.scenario != null:
        output["scenario"] = scenario_data_to_dict(state.scenario)
    else:
        ouput["scenario"] = null

    var player_data = []
    for data : Player_Data in state.player_data:
        player_data.append(player_data_to_dict(data))
    output["player_data"] = player_data

    var game_summary = []
    for turn in state.game_summary:
        game_summary.append(turn_to_dict(turn))
    output["game_summary"] = game_summary

    output["tick_num"] = state.tick_num as int

    var events_last_turn = []
    for event in state.events_last_turn:
        events_last_turn.append(event_to_dict(event))
    output["events_last_turn"] = events_last_turn

    var events_this_turn = []
    for event in state.events_this_turn:
        events_this_turn.append(event_to_dict(event))
    output["events_this_turn"] = events_this_turn

    output["player_score"] = [state.player_score[0] as int, state.player_score[1] as int]
    output["player_general_dead"] = [state.player_general_dead[0] as bool, state.player_general_dead[1] as bool]

    output["active_player"] = state.active_player as int
    output["order_points_remaining"] = state.order_points_remaining as int

    if state.pending_combat_data != null:
        output["pending_combat_data"] = combat_data_to_dict(state.pending_combat_data)
    else:
        output["pending_combat_data"] = null

    output["grid_array"] = grid_array_to_dict(state.grid_array) as Array

    output["next_instance_id"] = state.next_instance_id as int

static func match_state_from_dict(state : Dictionary) -> Match_State:
    # "Client" deserialises key-value state back to a native Match_State object
    # NOTE: The Client is always Player 2, and as such will flip all Vector2 values that it deserialises
    pass

# INTERNAL SERIALISATION OF CUSTOM CLASSES

static func scenario_data_to_dict(data : Scenario_Data) -> Dictionary:
    # Serialise Scenario_Data object to dict

    # TYPES:
    # Scenario_Data
        # - player_deployment_squares = Array[ Array[Vector2], Array[Vector2] ]
    # Scenario_The_Clearing
    pass

static func player_data_to_dict(data : Player_Data) -> Dictionary:
    # Serialise Player_Data object to dict
    pass

static func turn_to_dict(turn : Turn) -> Dictionary:
    # Serialise Turn object to dict
    pass

static func event_to_dict(event : Event) -> Dictionary:
    # Serialise Event object to dict
    pass

static func combat_data_to_dict(data : Pending_Combat_Data) -> Dictionary:
    # Serialise Pending_Combat_Data object to dict
    pass

static func grid_array_to_dict(grid : Array) -> Array:
    # Serialise grid array!!
    pass

static func vector_to_dict(pos : Vector2) -> Dictionary:
    return {
        "custom_class": "Vector2",
        "x": pos.x,
        "y": pos.y
    }

# INTERNAL DESERIALISATION OF CUSTOM CLASSES
# NOTE: Deserialisation assumes Client / Player 2 status, so all Vector2 values should be flipped.

# UTILITIES

static func flip_vector(pos : Vector2) -> Vector2:
    # ASSUMPTION: Board size is 23 x 18
    const WIDTH = 22 # takes zero-index into account
    const HEIGHT = 18 # takes zero-index into account

    retun Vector2(WIDTH - pos.x, HEIGHT - pos.y)