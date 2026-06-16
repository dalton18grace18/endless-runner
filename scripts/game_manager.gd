extends Node

# Game state
var score: float = 0.0
var coins: int = 0
var high_score: float = 0.0
var is_playing: bool = false
var current_speed: float = 300.0

# Called when a run starts
func start_game():
	score = 0.0
	coins = 0
	current_speed = 300.0
	is_playing = true

# Called every frame during gameplay to increment score
func add_score(delta: float):
	score += delta * (current_speed / 100.0)
	current_speed = min(current_speed + delta * 5.0, 800.0)  # speed cap

func add_coin():
	coins += 1
	SoundManager.play("coin")

func on_player_death():
	is_playing = false
	if score > high_score:
		high_score = score
	SaveData.add_coins(coins)
	SaveData.update_high_score(high_score)
	SaveData.save()
	# Small delay before showing game over screen
	await get_tree().create_timer(0.6).timeout
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")
