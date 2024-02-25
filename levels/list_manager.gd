extends CanvasLayer

@onready var list_item_prefab = preload("res://prefabs/ui_prefabs/saved_list_item_container.tscn")

@onready var lists_container = get_node("Lists_Manager_Panel/MarginContainer/ScrollContainer/VBoxContainer")

var unpacked_army_lists = {}

func _ready():
	refresh_saved_lists()

func refresh_saved_lists():
	for node in lists_container.get_children():
		node.queue_free()
	
	var all_files = DirAccess.get_files_at("user://army-lists")
	var lists_for_removal = []
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://army-lists/" + file, FileAccess.READ)
			var contents = JSON.parse_string(this_file.get_as_text())
			
			if !contents.has("version") || contents["version"] != MenuGlobals.client_version:
				lists_for_removal.append(file)
				continue
			
			unpacked_army_lists[file] = contents
			
			var item = list_item_prefab.instantiate()
			lists_container.add_child(item)
			item.set_list_path(file)
			item.set_list_faction(contents["faction"])
			
			item.connect("list_button_pressed", Callable(self, "_on_edit_list_pressed"))
			item.connect("list_edit_button_pressed", Callable(self, "_on_edit_list_pressed"))
			item.connect("list_delete_button_pressed", Callable(self, "_on_delete_list_pressed"))
	
	for list in lists_for_removal:
		print("LIST MANAGER: DELETED AN OUT OF DATE LIST")
		_on_delete_list_pressed(list)
	
	# Add a button for creating a new list
	var item = list_item_prefab.instantiate()
	lists_container.add_child(item)
	item.set_read_only()
	item.connect("list_button_pressed", Callable(self, "launch_list_builder"))

func launch_list_builder(_string : String):
	print("BOOM")
	get_tree().change_scene_to_file("res://levels/list_builder.tscn")

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_edit_list_pressed(list_path : String):
	print("@")
	MenuGlobals.editable_list_path = list_path
	MenuGlobals.editable_list_contents = unpacked_army_lists[list_path]
	get_tree().change_scene_to_file("res://levels/list_builder.tscn")

func _on_delete_list_pressed(list_path : String):
	var saves = DirAccess.open("user://army-lists")
	saves.remove(list_path)
	refresh_saved_lists()
