extends CharacterBody2D

const SPEED: float = 60.0
const GRAVITY: float = 900.0

var direction: float = -1.0

@onready var sprite: AnimatedSprite2D = %Sprite

@onready var left_ray: RayCast2D = %LeftRay
@onready var right_ray: RayCast2D = %RightRay


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if left_ray.is_colliding() and direction < 0.0:
		direction = 1.0
	elif right_ray.is_colliding() and direction > 0.0:
		direction = -1.0

	velocity.x = direction * SPEED

	sprite.flip_h = direction > 0.0

	move_and_slide()
