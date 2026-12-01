class_name Player2D
extends CharacterBody2D

const SPEED: float = 200.0
const JUMP_FORCE: float = -600.0
const GRAVITY: float = 58.0

var look_dir: float = 1.0

@onready var sprite: AnimatedSprite2D = %Sprite


func _physics_process(_delta: float) -> void:
	_handle_motion()
	_handle_animation()


func _handle_motion() -> void:
	if not is_on_floor():
		velocity.y += GRAVITY

	var is_jumping: bool = Input.is_action_pressed(&"jump")
	var axis_vector: float = Input.get_axis(&"left", &"right")

	velocity.x = axis_vector * SPEED

	if is_on_floor() and is_jumping:
		velocity.y = JUMP_FORCE

	if Input.is_action_just_released(&"jump"):
		velocity.y *= 0.4

	move_and_slide()


func _handle_animation() -> void:
	if velocity.x < 0:
		sprite.flip_h = true
		look_dir = -1.0
	elif velocity.x > 0:
		sprite.flip_h = false
		look_dir = 1.0

	if is_on_floor():
		sprite.play(&"idle" if velocity == Vector2.ZERO else &"run")
	else:
		sprite.play(&"jump" if velocity.y < 0 else &"fall")
