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
			"uid": key,
			"wins": value
		})
	
	# Sort by number of wins, descending
	output.sort_custom(func(a, b): return a.wins > b.wins)
	
	return output

func get_display_name_from_uid(uid : String):
	var collection : FirestoreCollection = Firebase.Firestore.collection("player-data")
	var document_task : FirestoreTask = collection.get_doc(uid)
	var document : FirestoreDocument = await document_task.get_document
	
	return document.doc_fields.displayName
