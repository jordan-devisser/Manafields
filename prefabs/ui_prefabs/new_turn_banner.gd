extends Label

var fading : bool = false

func _ready():
	await get_tree().create_timer(5).timeout
	queue_free()

func _process(delta):
	if fading:
		self.modulate.a -= 0.008

func init_text(string : String):
	self.text = string

func _on_area_2d_mouse_entered():
	if !fading:
		print("STARTED FADE")
		fading = true
