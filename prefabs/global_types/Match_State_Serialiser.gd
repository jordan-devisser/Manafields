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

    output["scenario"] = scenario_data_to_dict(state.scenario)

    var player_data = []
    for data in state.player_data:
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
    

static func match_state_from_dict(state : Dictionary) -> Match_State:
    # "Client" deserialises key-value state back to a native Match_State object
    # NOTE: The Client is always Player 2, and as such will flip all Vector2 values that it deserialises
    pass

# INTERNAL SERIALISATION / DESERIALISATION (PER CUSTOM CLASS)

static func scenario_data_to_dict(data : Scenario_Data) -> Dictionary:
    # Serialise Scenario_Data object to dict
    pass

static func player_data_to_dict(data : Player_Data) -> Dictionary:
    # Serialise Player_Data object to dict
    pass

static func turn_to_dict(turn : Turn) -> Dictionary:
    # Serialise Turn object to dict
    pass

# UTILITIES

static func flip_vector(pos : Vector2) -> Vector2:
    # ASSUMPTION: Board size is 23 x 18
    const WIDTH = 22 # takes zero-index into account
    const HEIGHT = 18 # takes zero-index into account

    retun Vector2(WIDTH - pos.x, HEIGHT - pos.y)