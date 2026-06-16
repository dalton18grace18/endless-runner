extends StaticBody2D

var speed: float = 300.0

func _process(delta):
	position.x -= speed * delta
	if position.x < -100:
		queue_free()
