extends Node
class_name Unit_State_Report

# ACTIVE UNITS ONLY

# Instance_id's for units that are eligible for a free Move, Fight, Shoot or Heroic order
var eligible_for_free_order : Array = []

# Instance_id's for units that have an auto-sixes buff active
var has_auto_sixes_buff : Array = []

# ALL UNITS - FROM GAME SUMMARY

# Instance_id's for units that received a Fight Order in the last two turns
var received_fight_order_this_turn : Array = []
var received_fight_order_last_turn : Array = []

# Instance_id's for units that received a Shoot Order in the last two turns
var received_shoot_order_this_turn : Array = []
var received_shoot_order_last_turn : Array = []

# Instance_id's for units that received a Heroic Ability Order in the last two turns
var received_ability_order_this_turn : Array = []
var received_ability_order_last_turn : Array = []

# Instance_id's for units that have their faction ultimate applied
var humans_ability_applies : Array = []
var orcs_ability_applies : Array = []

# ALL UNITS - FROM EVENTS_THIS_TURN AND EVENTS_LAST_TURN

# Instance_id's for units that moved (for any reason, except teleporting) in the last two turns
var moved_this_turn : Array = []
var moved_last_turn : Array = []

# Instance_id's for units that teleported in the last two turns
var teleported_this_turn : Array = []
var teleported_last_turn : Array = []

# Instance_id's for units that were damaged this turn
var damaged_this_turn : Array = []

# Instance_id's for units that received healing this turn
var healed_this_turn : Array = []

# ALL UNITS, FROM PENDING_COMBAT_DATA

# Instance_id's for units currently involved in a combat
var currently_attacking : Array = []
var currently_targeted : Array = []

# ALL UNITS, CHECKED PER OBJECTIVE

# Instance_id's for units with hero objective buff
var has_objective_buff : Array = []