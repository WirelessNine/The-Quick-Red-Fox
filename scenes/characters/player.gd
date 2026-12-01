class_name Player2D
extends CharacterBody2D

const SPEED: float = 120.0
const ROLL_SPEED: float = 250.0
const JUMP_FORCE: float = -300.0
const GRAVITY: float = 900.0
const FALL_GRAVITY: float = 1300.0

var look_dir: float = 1.0
var is_rolling: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite


func _physics_process(delta: float) -> void:
	_handle_motion(delta)
	_handle_animation()


func _handle_motion(delta: float) -> void:
	if not is_on_floor():
		velocity.y += (GRAVITY if velocity.y < 0.0 else FALL_GRAVITY) * delta

	var is_jumping: bool = Input.is_action_pressed(&"jump")
	var axis_vector: float = Input.get_axis(&"left", &"right")

	if Input.is_action_just_pressed(&"roll") and not velocity.x == 0.0:
		is_rolling = true

	if (
		velocity.x == 0.0
		or (Input.is_action_just_released(&"left") or Input.is_action_just_released(&"right"))
	):
		is_rolling = false

	velocity.x = axis_vector * (SPEED if not is_rolling else ROLL_SPEED)

	if is_on_floor() and is_jumping:
		velocity.y = JUMP_FORCE

	if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	move_and_slide()


func _handle_animation() -> void:
	if velocity.x < 0:
		look_dir = -1.0
	elif velocity.x > 0:
		look_dir = 1.0

	sprite.flip_h = look_dir < 0.0

	if is_rolling:
		sprite.play(&"roll")
	else:
		if is_on_floor():
			sprite.play(&"idle" if velocity == Vector2.ZERO else &"run")
		else:
			sprite.play(&"jump" if velocity.y < 0 else &"fall")
