extends Label


func _ready():
	await get_tree().create_timer(5).timeout
	queue_free()

func init_text(string : String):
	self.text = string
