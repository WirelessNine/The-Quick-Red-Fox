class_name Player2D
extends CharacterBody2D

signal died

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL,
	ROLL,
	GRAB,
	DEAD,
}

const SPEED: float = 120.0
const ROLL_SPEED: float = 250.0
const JUMP_FORCE: float = -300.0
const GRAB_FALL_REDUCTION: float = 0.2
const GRAVITY: float = 900.0
const FALL_GRAVITY: float = 1300.0

var look_dir: float = 1.0
var axis_direction: float = 0.0

var current_state: State

var has_jumped: bool = false
var can_jump: bool = true

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var coyote_timer: Timer = %CoyoteTimer
@onready var animation_player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	change_state(State.IDLE)


func _physics_process(delta: float) -> void:
	_state_process(delta)
	_handle_animation()


func kill() -> void:
	if current_state == State.DEAD:
		return

	change_state(State.DEAD)
	set_physics_process(false)

	died.emit()


func apply_gravity(amount: float, delta: float) -> void:
	velocity.y += amount * delta


func apply_movement(amount: float) -> void:
	velocity.x = axis_direction * amount


func change_state(new_state: State) -> void:
	if current_state == new_state:
		return

	current_state = new_state

	_state_setup()


func can_wall_grip() -> bool:
	if not (is_on_wall() and not is_on_floor()):
		return false

	var wall_normal_direction: float = sign(get_wall_normal().x)

	if (not wall_normal_direction + axis_direction == 0) or velocity.y < 0.0:
		return false

	return true


func _state_setup() -> void:
	match current_state:
		State.IDLE, State.RUN:
			coyote_timer.stop()
			has_jumped = false
			can_jump = true

		State.JUMP:
			velocity.y = JUMP_FORCE
			has_jumped = true
			can_jump = false

		State.FALL:
			if not has_jumped:
				coyote_timer.start()

		State.DEAD:
			sprite.play(&"death")
			sprite.z_index = 1
			animation_player.play(&"death")


func _state_process(delta: float) -> void:
	axis_direction = Input.get_axis(&"left", &"right")

	match current_state:
		State.IDLE, State.RUN:
			apply_movement(SPEED)

			if not is_on_floor():
				change_state(State.FALL)
			elif Input.is_action_pressed(&"jump") and can_jump:
				change_state(State.JUMP)
			elif Input.is_action_just_pressed(&"roll") and current_state == State.RUN:
				change_state(State.ROLL)
			else:
				if axis_direction == 0.0:
					change_state(State.IDLE)
				else:
					change_state(State.RUN)

		State.JUMP:
			apply_movement(SPEED)
			apply_gravity(GRAVITY, delta)

			if Input.is_action_just_released(&"jump"):
				velocity.y *= 0.5

			if velocity.y > 0.0:
				change_state(State.FALL)

		State.FALL:
			apply_movement(SPEED)
			apply_gravity(FALL_GRAVITY, delta)

			if is_on_floor():
				change_state(State.IDLE)
			elif Input.is_action_pressed(&"jump") and can_jump:
				change_state(State.JUMP)
			elif can_wall_grip():
				change_state(State.GRAB)

		State.ROLL:
			apply_movement(ROLL_SPEED)
			apply_gravity(GRAVITY, delta)

			if velocity.x == 0.0 or axis_direction == 0.0:
				change_state(State.IDLE)
			elif not is_on_floor():
				change_state(State.FALL)
			elif Input.is_action_pressed(&"jump") and can_jump:
				change_state(State.JUMP)

		State.GRAB:
			apply_movement(SPEED)
			apply_gravity(GRAVITY * GRAB_FALL_REDUCTION, delta)

			if is_on_floor():
				change_state(State.IDLE)
			elif not can_wall_grip():
				change_state(State.FALL)
			elif Input.is_action_just_pressed(&"jump"):
				change_state(State.JUMP)

	move_and_slide()


func _handle_animation() -> void:
	if velocity.x < 0:
		look_dir = -1.0
	elif velocity.x > 0:
		look_dir = 1.0

	sprite.flip_h = look_dir < 0.0

	match current_state:
		State.IDLE:
			sprite.play(&"idle")
		State.RUN:
			sprite.play(&"run")
		State.JUMP:
			sprite.play(&"jump")
		State.FALL:
			sprite.play(&"fall")
		State.ROLL:
			sprite.play(&"roll")
		State.GRAB:
			sprite.play(&"grab")


func _on_coyote_timer_timeout() -> void:
	can_jump = false


func _on_hurt_box_body_entered(_body: Node2D) -> void:
	kill()
