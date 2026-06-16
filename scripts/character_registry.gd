extends Node

# -----------------------------------------------------------------------
# CHARACTER REGISTRY
# To reskin: swap sprite paths. Each "sprite" points to a SpriteFrames
# resource (.tres) that holds idle/run/jump/death animations.
#
# Free sprite sources:
#   - kenney.nl/assets/jumper-pack  (default, ninja, robot)
#   - kenney.nl/assets/platformer-characters-1
#   - opengameart.org (search CC0 character sprites)
#
# currency: "coins" = earnable in-game | "gems" = premium | "free" = starter
# -----------------------------------------------------------------------

const CHARACTERS = {
	"default": {
		"name": "Blocky",
		"sprite": "res://assets/sprites/chars/default.tres",
		"cost": 0,
		"currency": "free",
		"description": "The original. Always reliable.",
		"color": Color(0.3, 0.7, 1.0)
	},
	"ninja": {
		"name": "Shadow",
		"sprite": "res://assets/sprites/chars/ninja.tres",
		"cost": 300,
		"currency": "coins",
		"description": "Stealthy. Very sneaky.",
		"color": Color(0.2, 0.2, 0.2)
	},
	"alien": {
		"name": "Zorp",
		"sprite": "res://assets/sprites/chars/alien.tres",
		"cost": 500,
		"currency": "coins",
		"description": "From a galaxy far, far away.",
		"color": Color(0.4, 1.0, 0.4)
	},
	"robot": {
		"name": "Bolt",
		"sprite": "res://assets/sprites/chars/robot.tres",
		"cost": 800,
		"currency": "coins",
		"description": "100% robot. 0% feelings.",
		"color": Color(0.8, 0.8, 0.9)
	},
	"wizard": {
		"name": "Zappy",
		"sprite": "res://assets/sprites/chars/wizard.tres",
		"cost": 1200,
		"currency": "coins",
		"description": "Knows one spell. It's a good one.",
		"color": Color(0.6, 0.2, 0.9)
	},
	"pirate": {
		"name": "Plank",
		"sprite": "res://assets/sprites/chars/pirate.tres",
		"cost": 1500,
		"currency": "coins",
		"description": "Arr. That's it. Just arr.",
		"color": Color(0.6, 0.4, 0.2)
	},
	"astronaut": {
		"name": "Cosmo",
		"sprite": "res://assets/sprites/chars/astronaut.tres",
		"cost": 2000,
		"currency": "coins",
		"description": "Lost in space. Doing fine.",
		"color": Color(1.0, 1.0, 1.0)
	},
	"dino": {
		"name": "Rex",
		"sprite": "res://assets/sprites/chars/dino.tres",
		"cost": 2500,
		"currency": "coins",
		"description": "Extinct? Not anymore.",
		"color": Color(0.2, 0.8, 0.3)
	},
	"ghost": {
		"name": "Spook",
		"sprite": "res://assets/sprites/chars/ghost.tres",
		"cost": 10,
		"currency": "gems",
		"description": "Boo.",
		"color": Color(0.9, 0.9, 1.0)
	},
	"dragon": {
		"name": "Ember",
		"sprite": "res://assets/sprites/chars/dragon.tres",
		"cost": 15,
		"currency": "gems",
		"description": "Breathes fire. Indoor cat.",
		"color": Color(1.0, 0.3, 0.1)
	},
	"unicorn": {
		"name": "Glitter",
		"sprite": "res://assets/sprites/chars/unicorn.tres",
		"cost": 20,
		"currency": "gems",
		"description": "Leaves sparkles everywhere.",
		"color": Color(1.0, 0.5, 0.9)
	},
	"viking": {
		"name": "Bjorn",
		"sprite": "res://assets/sprites/chars/viking.tres",
		"cost": 25,
		"currency": "gems",
		"description": "Pillages. Codes in Rust.",
		"color": Color(0.7, 0.5, 0.2)
	},
}

func get_unlocked() -> Array:
	var result = []
	for char_id in CHARACTERS:
		if SaveData.is_unlocked(char_id):
			result.append(char_id)
	return result

func try_unlock(char_id: String) -> bool:
	var char_data = CHARACTERS.get(char_id)
	if char_data == null or SaveData.is_unlocked(char_id):
		return false

	var success = false
	match char_data["currency"]:
		"free":
			success = true
		"coins":
			success = SaveData.spend_coins(char_data["cost"])
		"gems":
			success = SaveData.spend_gems(char_data["cost"])

	if success:
		SaveData.unlock_character(char_id)
		SoundManager.play("unlock")

	return success
