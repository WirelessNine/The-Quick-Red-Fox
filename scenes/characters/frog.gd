extends CharacterBody2D

const SPEED: float = 80.0
const JUMP_FORCE: float = -240.0
const GRAVITY: float = 900.0

var jump_direction: float = 0.0

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var jump_timer: Timer = %JumpTimer


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		velocity.x = jump_direction * SPEED
	else:
		velocity.x = 0.0

	move_and_slide()

	if is_on_floor():
		sprite.play(&"idle")
	else:
		sprite.play(&"jump" if velocity.y < 0 else &"fall")

	if velocity.x < 0:
		sprite.flip_h = false
	elif velocity.x > 0:
		sprite.flip_h = true


func _on_jump_timer_timeout() -> void:
	velocity.y = JUMP_FORCE
	jump_direction = -1.0 if randf() < 0.5 else 1.0

	jump_timer.start(randf_range(1.0, 5.0))
