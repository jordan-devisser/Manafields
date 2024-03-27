extends Node

var firebase_uid = null
var display_name = null

var editable_list_path = null
var editable_list_contents = null

var client_version = "Client version: Alpha 0.4.0"

# Main menu data pulled from Firebase
var leaderboard_dict = null
var faction_winrate_dict = null
var last_update_time = null
