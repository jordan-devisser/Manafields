extends HBoxContainer

@onready var sprite = $Sprite
@onready var name_label = $Name_Label

func set_unit(unit : Unit, num : int):
	sprite.texture = GlobalTextures.STATIC_TEXTURES[unit.faction][unit.unit_name]
	
	if unit is Hero_Unit:
		name_label.text = unit.pretty_name
	else:
		name_label.text = unit.pretty_name + " x" + str(num)
