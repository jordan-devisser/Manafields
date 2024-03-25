extends CanvasLayer

# Before submit, ensure display name contains only a-z and A-Z
# On submit, check that display name is unique, submit if so, else notify

@onready var display_name_field = $VBoxContainer2/PanelContainer/VBoxContainer/Display_Name_Field
@onready var warning_label = $Warning_Label

func _on_confirm_button_pressed():
	if !form_valid():
		return
	
	var display_name = display_name_field.text
	
	var available = await name_available(display_name)
	
	if available:
		await create_new_player_data_record(display_name)
		await create_new_display_name_record(display_name)
		MenuGlobals.display_name = display_name
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")
	else:
		warning_label.text = "Display name already exists!"

func name_available(name : String):
	var collection : FirestoreCollection = Firebase.Firestore.collection("display-names")
	var document_task : FirestoreTask = collection.get_doc(name)
	var document : FirestoreDocument = await document_task.get_document
	
	if document != null:
		return false
	else:
		return true

func create_new_player_data_record(display_name : String):
	var data : Dictionary = {
		"userID": MenuGlobals.firebase_uid,
		"displayName": display_name,
		"profilePictureID": 0,
		"totalLosses": 0,
		"totalWins": 0
	}
	
	var firestore_collection : FirestoreCollection = Firebase.Firestore.collection("player-data")
	var add_task : FirestoreTask = firestore_collection.add(MenuGlobals.firebase_uid, data)
	var document = await add_task.task_finished
	return document

func create_new_display_name_record(display_name : String):
	var data : Dictionary = {
		"userID": MenuGlobals.firebase_uid
	}
	
	var firestore_collection : FirestoreCollection = Firebase.Firestore.collection("display-names")
	var add_task : FirestoreTask = firestore_collection.add(display_name, data)
	var document = await add_task.task_finished
	return document

func form_valid():
	var letters : Array = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".split()
	var display_name : String = display_name_field.text
	
	if display_name.length() < 6:
		warning_label.text = "Display names should include at least 6 letters!"
		return false
	
	for i in range(0, display_name.length()):
		if display_name[i] not in letters:
			warning_label.text = "Please use only characters a-z and A-Z in your display name."
			return false
	
	return true
