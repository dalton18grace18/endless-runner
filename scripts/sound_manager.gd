extends Node

# Preload all audio here. Replace .ogg paths with your actual downloaded files.
# All free sources listed in comments.

var sounds: Dictionary = {}
# sounds are loaded dynamically to avoid crashes if files are missing during dev

const SOUND_PATHS = {
	# freesound.org - search these terms, all CC0 licensed
	"jump":   "res://assets/audio/jump.ogg",       # search: "cartoon jump"
	"coin":   "res://assets/audio/coin.ogg",       # search: "coin pickup"
	"death":  "res://assets/audio/death.ogg",      # search: "cartoon fail"
	"unlock": "res://assets/audio/unlock.ogg",     # search: "level up fanfare"
	"reward": "res://assets/audio/reward.ogg",     # search: "reward chime"
	"button": "res://assets/audio/button.ogg",     # search: "ui click pop"
}

var music_player: AudioStreamPlayer

func _ready():
	for key in SOUND_PATHS:
		if ResourceLoader.exists(SOUND_PATHS[key]):
			sounds[key] = load(SOUND_PATHS[key])

func play(sound_name: String):
	if sound_name not in sounds:
		return
	var player = AudioStreamPlayer.new()
	player.stream = sounds[sound_name]
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func play_music(path: String):
	if music_player and music_player.playing:
		music_player.queue_free()
	if not ResourceLoader.exists(path):
		return
	music_player = AudioStreamPlayer.new()
	music_player.stream = load(path)
	music_player.bus = "Music"
	music_player.autoplay = true
	# Loop the music
	var stream = music_player.stream
	if stream is AudioStreamOGGVorbis:
		stream.loop = true
	add_child(music_player)
	music_player.play()

func stop_music():
	if music_player:
		music_player.stop()
