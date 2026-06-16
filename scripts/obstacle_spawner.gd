extends Node2D

@export var obstacle_scene: PackedScene
@export var coin_scene: PackedScene

var spawn_timer: Timer
var coin_timer: Timer
var base_interval: float = 1.8

func _ready():
	spawn_timer = Timer.new()
	spawn_timer.connect("timeout", _spawn_obstacle)
	add_child(spawn_timer)
	spawn_timer.start(base_interval)

	coin_timer = Timer.new()
	coin_timer.connect("timeout", _spawn_coin)
	add_child(coin_timer)
	coin_timer.start(1.2)

func _process(_delta):
	# Increase difficulty over time by shrinking spawn interval
	var t = GameManager.score / 500.0
	spawn_timer.wait_time = max(base_interval - t * 0.4, 0.7)

func _spawn_obstacle():
	if not GameManager.is_playing:
		return
	var obs = obstacle_scene.instantiate()
	# Random height variation for variety
	var y = randi_range(480, 600)
	obs.position = Vector2(450, y)
	obs.speed = GameManager.current_speed
	add_child(obs)

func _spawn_coin():
	if not GameManager.is_playing:
		return
	# Spawn a row of 1-3 coins occasionally
	var count = randi_range(1, 3)
	for i in range(count):
		var c = coin_scene.instantiate()
		c.position = Vector2(450 + i * 60, randi_range(300, 520))
		c.speed = GameManager.current_speed
		add_child(c)
