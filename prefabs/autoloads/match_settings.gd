extends Node

var is_hotseat_game : bool = false
var is_online_game : bool = false

var p1_army_list_basic : Dictionary
var p2_army_list_basic : Dictionary

var resume_state : Match_State = null # Server holds a match state object for resuming games
var new_game_only : bool = true # Client flags whether they are happy to join a resumed game

var scenario = "" 
# Options: ["the_clearing", "the_tombstones", "the_ritual_grounds", "the_crucible", "the_temple", "the_prison"]
