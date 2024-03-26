extends Node

func get_leaderboard() -> Array:
	var collection : FirestoreCollection = Firebase.Firestore.collection("leaderboard")
	var document_task : FirestoreTask = collection.get_doc("season-1")
	var document : FirestoreDocument = await document_task.get_document
	var dict = FirestoreDocument.fields2dict(document.document)
	
	var output = []
	
	for key in dict:
		var value = dict[key]
		output.append({
			"uid": key.split("_")[1],
			"wins": value
		})
	
	# Sort by number of wins, descending
	output.sort_custom(func(a, b): return a.wins > b.wins)
	
	print("FirebaseHelpers: Fetched leaderboard!")
	return output

func submit_player_win():
	# Get the leaderboard, find the local player's score. If none exists, set it to 0 locally before writing
	var leaderboard : Array = await get_leaderboard()
	var local_player_wins : int = 0
	
	for entry in leaderboard:
		if entry.uid == MenuGlobals.firebase_uid:
			local_player_wins = entry.wins
	
	var data = {
		'uid_' + MenuGlobals.firebase_uid: local_player_wins + 1
	}
	
	var collection : FirestoreCollection = Firebase.Firestore.collection("leaderboard")
	var up_task : FirestoreTask = collection.update("season-1", data)#FirestoreDocument.dict2fields(data))
	var document = await up_task.task_finished
	
	print("FirebaseHelpers: Submitted player win! Data: " + str(data))

func submit_faction_win(winning_faction : String, losing_faction : String):
	const FACTIONS = ["humans", "elves", "orcs", "undead"]
	
	if winning_faction not in FACTIONS || losing_faction not in FACTIONS:
		print("ERROR - Attempted to submit a faction win, but one of the provided factions was not found.")
	
	if winning_faction == losing_faction:
		print("ERROR - Attempted to submit a mirror match to faction wins.")
	
	var opponent_field_name
	
	match losing_faction:
		"humans":
			opponent_field_name = "vsHumans"
		"elves":
			opponent_field_name = "vsElves"
		"orcs":
			opponent_field_name = "vsOrcs"
		"undead":
			opponent_field_name = "vsUndead"
	
	# Get the current number of wins for this faction vs this opponent
	var collection : FirestoreCollection = Firebase.Firestore.collection("faction-winrates")
	var document_task : FirestoreTask = collection.get_doc(winning_faction)
	var document : FirestoreDocument = await document_task.get_document
	
	var current_value = document.doc_fields[opponent_field_name]
	
	var data = {
		opponent_field_name: current_value + 1
	}
	
	# Submit a win by adding 1 to the current value
	var up_task : FirestoreTask = collection.update(winning_faction, data)#FirestoreDocument.dict2fields(data))
	var result = await up_task.task_finished
	
	print("FirebaseHelpers: Submitted faction win! Data: " + str(data))

func get_display_name_from_uid(uid : String):
	var collection : FirestoreCollection = Firebase.Firestore.collection("player-data")
	var document_task : FirestoreTask = collection.get_doc(uid)
	var document : FirestoreDocument = await document_task.get_document
	
	print("FirebaseHelpers: Fetched displayName from uid!")
	return document.doc_fields.displayName
