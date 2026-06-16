extends CharacterBody2D

const GRAVITY = 1200.0
const JUMP_FORCE = -650.0
const DOUBLE_JUMP_FORCE = -550.0

var can_double_jump: bool = false
var is_dead: bool = false
var jump_count: int = 0

@onready var sprite = $AnimatedSprite2D
@onready var particles = $CoinParticles

func _ready():
	# Load selected character sprite sheet
	var char_id = SaveData.data["selected_char"]
	var char_data = CharacterRegistry.CHARACTERS.get(char_id, CharacterRegistry.CHARACTERS["default"])
	if ResourceLoader.exists(char_data["sprite"]):
		sprite.sprite_frames = load(char_data["sprite"])

func _physics_process(delta):
	if is_dead:
		return

	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		jump_count = 0

	# Tap/click to jump
	if Input.is_action_just_pressed("tap"):
		if is_on_floor():
			_jump(JUMP_FORCE)
		elif jump_count < 1:  # one double jump
			_jump(DOUBLE_JUMP_FORCE)

	move_and_slide()

	# Score tracking
	if GameManager.is_playing:
		GameManager.add_score(delta)

func _jump(force: float):
	velocity.y = force
	jump_count += 1
	SoundManager.play("jump")
	sprite.play("jump")

func collect_coin():
	GameManager.add_coin()
	# Burst particle effect at coin location handled by coin scene

func die():
	if is_dead:
		return
	is_dead = true
	sprite.play("death")
	SoundManager.play("death")
	# Screen shake via camera
	var cam = get_tree().get_first_node_in_group("camera")
	if cam:
		cam.shake(0.3, 8.0)
	GameManager.on_player_death()

func _on_hitbox_body_entered(body):
	if body.is_in_group("obstacle"):
		die()

func _on_hitbox_area_entered(area):
	if area.is_in_group("coin"):
		collect_coin()
		area.queue_free()
