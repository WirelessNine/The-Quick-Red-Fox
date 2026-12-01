extends Camera2D

const LOOK_AHEAD_DISTANCE: float = 12.0
const LOOK_AHEAD_SPEED: float = 5.0

@export var player: Player2D


func _ready() -> void:
	global_position = player.global_position
	reset_physics_interpolation()
	reset_smoothing()


func _physics_process(delta: float) -> void:
	if not player:
		return

	global_position = player.global_position

	offset.x = lerpf(
		offset.x,
		LOOK_AHEAD_DISTANCE * player.look_dir,
		1.0 - exp(-LOOK_AHEAD_SPEED * delta),
	)
