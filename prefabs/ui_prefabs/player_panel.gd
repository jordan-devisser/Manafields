extends VBoxContainer

@onready var order_points_container = get_node("HBoxContainer").get_node("Order_Points_Container")
@onready var morale_points_container = get_node("Morale_Points_Container")

@onready var user_texture = get_node("HBoxContainer").get_node("VBoxContainer").get_node("Container").get_node("User_Texture")
@onready var score_label = get_node("HBoxContainer").get_node("VBoxContainer").get_node("Score_Panel").get_node("Score_Label")

@onready var sprites = {
	"elves": preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
	"humans": preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
	"orcs": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
	"undead": preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png")
}

# Called when the node enters the scene tree for the first time.
func _ready():
	var num_order_points = RandomNumberGenerator.new().randi_range(0, 3)
	var num_morale_points = RandomNumberGenerator.new().randi_range(0, 5)

func update_player_panel(num_order_points : int, num_morale_points : int, num_score : int, faction : String):
	order_points_container.update_order_points(num_order_points)
	morale_points_container.update_morale_points(num_morale_points)
	score_label.text = str(num_score)
	
	if faction in ["elves", "humans", "orcs", "undead"]:
		user_texture.texture = sprites[faction]
	
