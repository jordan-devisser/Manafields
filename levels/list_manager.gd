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
	
	for file in all_files:
		if file.contains(".json"):
			var this_file = FileAccess.open("user://army-lists/" + file, FileAccess.READ)
			if this_file == null:
				print("FAILED TO OPEN user://army-lists/" + file)
				continue
			var contents = JSON.parse_string(this_file.get_as_text())
			
			if !contents.has("version") || contents["version"] != MenuGlobals.client_version:
				print("SKIP LISTS THAT ARE OUT OF VERSION")
				continue
			
			unpacked_army_lists[file] = contents
			
			var item = list_item_prefab.instantiate()
			lists_container.add_child(item)
			item.set_list_path(file)
			item.set_list_faction(contents["faction"])
			
			item.connect("list_button_pressed", Callable(self, "_on_edit_list_pressed"))
			item.connect("list_edit_button_pressed", Callable(self, "_on_edit_list_pressed"))
			item.connect("list_delete_button_pressed", Callable(self, "_on_delete_list_pressed"))
	
	# Add a button for creating a new list
	var item = list_item_prefab.instantiate()
	lists_container.add_child(item)
	item.set_read_only()
	item.connect("list_button_pressed", Callable(self, "launch_list_builder"))

func launch_list_builder(_string : String):
	get_tree().change_scene_to_file("res://levels/list_builder.tscn")

func delete_list(list_path : String):
	var saves = DirAccess.open("user://army-lists")
	saves.remove(list_path)

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")

func _on_edit_list_pressed(list_path : String):
	MenuGlobals.editable_list_path = list_path
	MenuGlobals.editable_list_contents = unpacked_army_lists[list_path]
	get_tree().change_scene_to_file("res://levels/list_builder.tscn")

func _on_delete_list_pressed(list_path : String):
	delete_list(list_path)
	refresh_saved_lists()
