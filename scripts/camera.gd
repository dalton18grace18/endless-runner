extends Camera2D

var shake_duration: float = 0.0
var shake_strength: float = 0.0
var original_offset: Vector2 = Vector2.ZERO

func _ready():
	add_to_group("camera")
	original_offset = offset

func shake(duration: float, strength: float):
	shake_duration = duration
	shake_strength = strength

func _process(delta):
	if shake_duration > 0:
		shake_duration -= delta
		offset = original_offset + Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		offset = original_offset
