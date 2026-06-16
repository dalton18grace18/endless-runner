extends Node

const SAVE_PATH = "user://save.json"

var data: Dictionary = {
	"coins": 0,
	"gems": 0,
	"high_score": 0.0,
	"unlocked_chars": ["default"],
	"selected_char": "default",
	"no_ads": false,
	"daily_login_streak": 0,
	"last_login_date": ""
}

func _ready():
	load_data()
	check_daily_login()

func load_data():
	if not FileAccess.file_exists(SAVE_PATH):
		save()
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var json = JSON.new()
	var err = json.parse(file.get_as_text())
	if err == OK:
		var loaded = json.get_data()
		for key in loaded:
			data[key] = loaded[key]

func save():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func add_coins(amount: int):
	data["coins"] += amount
	save()

func spend_coins(amount: int) -> bool:
	if data["coins"] >= amount:
		data["coins"] -= amount
		save()
		return true
	return false

func add_gems(amount: int):
	data["gems"] += amount
	save()

func spend_gems(amount: int) -> bool:
	if data["gems"] >= amount:
		data["gems"] -= amount
		save()
		return true
	return false

func unlock_character(char_id: String):
	if char_id not in data["unlocked_chars"]:
		data["unlocked_chars"].append(char_id)
		save()

func is_unlocked(char_id: String) -> bool:
	return char_id in data["unlocked_chars"]

func set_selected_char(char_id: String):
	data["selected_char"] = char_id
	save()

func update_high_score(score: float):
	if score > data["high_score"]:
		data["high_score"] = score
		save()

func check_daily_login():
	var today = Time.get_date_string_from_system()
	if data["last_login_date"] != today:
		data["last_login_date"] = today
		data["daily_login_streak"] += 1
		# Reward: gems scale with streak, capped at 5
		var gem_reward = min(data["daily_login_streak"], 5)
		add_gems(gem_reward)
		save()
