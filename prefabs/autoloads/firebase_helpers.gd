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

func get_faction_winrates() -> Dictionary:
	var collection : FirestoreCollection = Firebase.Firestore.collection("faction-winrates")
	
	var output = {}
	const FACTIONS = ["humans", "elves", "orcs", "undead"]
	
	for faction in FACTIONS:
		var document_task : FirestoreTask = collection.get_doc(faction)
		var document : FirestoreDocument = await document_task.get_document
		
		var wins = document.doc_fields.wins
		var losses = document.doc_fields.losses
		var mirrors = document.doc_fields.mirrors
		var winrate = floor((wins / (wins + losses)) * 100) if wins + losses > 0 else 0
		
		output[faction] = {
			"wins": wins,
			"losses": losses,
			"mirrors": mirrors,
			"winrate": winrate
		}
	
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
	var up_task : FirestoreTask = collection.update("season-1", data)
	var document = await up_task.task_finished
	
	print("FirebaseHelpers: Submitted player win! Data: " + str(data))

func submit_faction_results(winning_faction : String, losing_faction : String):
	const FACTIONS = ["humans", "elves", "orcs", "undead"]
	
	if winning_faction not in FACTIONS || losing_faction not in FACTIONS:
		print("ERROR - Attempted to submit a faction win, but one of the provided factions was not found.")
	
	# If match was mirror match, submit +1 to faction.mirrors ONLY ONCE
	# Elif match was not a mirror match, submit a +1 to winning_faction.wins and a +1 to losing_faction.wins
	
	if winning_faction == losing_faction:
		# MIRROR MATCH - Increment faction.mirrors by 1
		var collection : FirestoreCollection = Firebase.Firestore.collection("faction-winrates")
		var document_task : FirestoreTask = collection.get_doc(winning_faction)
		var document : FirestoreDocument = await document_task.get_document
		
		var current_value = document.doc_fields.mirrors
		
		var data = {
			"mirrors": current_value + 1
		}
		
		var up_task : FirestoreTask = collection.update(winning_faction, data)
		var result = await up_task.task_finished
		
		print("FirebaseHelpers: Submitted " + winning_faction + " mirror match! Data: " + str(data))
		
		return
	
	elif winning_faction != losing_faction:
		# FACTION WIN VS NON-MIRROR FACTION - Increment faction.wins by 1 for winner, increment faction.losses by 1 for loser
		var collection : FirestoreCollection = Firebase.Firestore.collection("faction-winrates")
		
		# Fetch winning faction's current win score
		var winner_document_task : FirestoreTask = collection.get_doc(winning_faction)
		var winner_document : FirestoreDocument = await winner_document_task.get_document
		var winner_current_value = winner_document.doc_fields.wins
		
		# Fetch losing faction's current loss score
		var loser_document_task : FirestoreTask = collection.get_doc(losing_faction)
		var loser_document : FirestoreDocument = await loser_document_task.get_document
		var loser_current_value = loser_document.doc_fields.losses
		
		var winner_data = {
			"wins": winner_current_value + 1
		}
		
		var loser_data = {
			"losses": loser_current_value + 1
		}
		
		var winner_up_task : FirestoreTask = collection.update(winning_faction, winner_data)
		var winner_result = await winner_up_task.task_finished
		
		var loser_up_task : FirestoreTask = collection.update(losing_faction, loser_data)
		var loser_result = await loser_up_task.task_finished
		
		print("FirebaseHelpers: Submitted a win for " + winning_faction + " and a loss for " + losing_faction + "! Data:\n" + str(winner_data) + "\n" + str(loser_data))

func get_display_name_from_uid(uid : String):
	var collection : FirestoreCollection = Firebase.Firestore.collection("player-data")
	var document_task : FirestoreTask = collection.get_doc(uid)
	var document : FirestoreDocument = await document_task.get_document
	
	print("FirebaseHelpers: Fetched displayName from uid!")
	return document.doc_fields.displayName
