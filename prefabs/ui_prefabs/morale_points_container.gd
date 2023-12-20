extends HBoxContainer

@onready var empty_texture = preload("res://art/ui/small_empty_morale_point_icon.png")
@onready var filled_texture = preload("res://art/ui/small_morale_point_icon.png")

@onready var icons = [$MP_0, $MP_1, $MP_2, $MP_3, $MP_4]

func _ready():
	update_morale_points(0)

func update_morale_points(num_points : int):
	if num_points > 5:
		assert(false, "ERROR: Attempted to update morale points to a number beyond 5!")
	
	# Reset all
	for icon in icons:
		icon.texture = empty_texture
	
	for i in range(num_points):
		icons[i].texture = filled_texture
