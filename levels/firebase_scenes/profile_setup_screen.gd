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
		create_new_player_data_record(display_name)
		get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func name_available(name : String):
	var query : FirestoreQuery = FirestoreQuery.new()
	
	query.from("player-data")
	query.where("displayName", FirestoreQuery.OPERATOR.EQUAL, name)
	query.limit(1)
	
	var result : Array = await Firebase.Firestore.query(query).result_query

	if result.size() > 0:
		return false
	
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

func form_valid():
	var letters : Array = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".split()
	var display_name : String = display_name_field.text
	
	for i in range(0, display_name.length()):
		if display_name[i] not in letters:
			warning_label.text = "Please use only characters a-z and A-Z in your display name."
			return false
	
	return true
