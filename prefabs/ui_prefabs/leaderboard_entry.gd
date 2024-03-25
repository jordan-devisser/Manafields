extends HBoxContainer

@onready var place_num_label = $Place_Number_Label
@onready var display_name_label = $Display_Name_Label
@onready var num_wins_label = $Num_Wins_Label

func init_entry(place_num : int, display_name : String, num_wins : int):
	place_num_label.text = str(place_num) + "."
	display_name_label.text = display_name
	num_wins_label.text = "WINS: " + str(num_wins)
