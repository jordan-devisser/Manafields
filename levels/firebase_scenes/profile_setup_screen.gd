extends CanvasLayer

# Before submit, ensure display name contains only a-z and A-Z
# On submit, check that display name is unique, submit if so, else notify

@onready var display_name_field = $VBoxContainer2/PanelContainer/VBoxContainer/Display_Name_Field
@onready var warning_label = $Warning_Label

func _on_confirm_button_pressed():
	if !form_valid():
		return
	
	print("BLAH")
	
	#var available = await name_available(display_name_field.text)
	
	#print(display_name_field.text + " available: " + str(available))

func name_available(name : String):
	var query : FirestoreQuery = FirestoreQuery.new()
	
	query.from("player-data")
	query.where("displayName", FirestoreQuery.OPERATOR.EQUAL, name)
	
	var result : Array = await Firebase.Firestore.query(query).result_query

	if result.size() > 0:
		return false
	
	return true

func form_valid():
	var letters : Array = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".split()
	var display_name : String = display_name_field.text
	
	for i in range(0, display_name.length()):
		if display_name[i] not in letters:
			warning_label.text = "Please use only characters a-z and A-Z in your display name."
			return false
