## FleeState - afasta-se do player após a captura e depois volta a patrulhar.

class_name FleeState
extends EnemyState

var _flee_timer: float = 0.0


func enter() -> void:
	if controller != null:
		_flee_timer = controller.flee_duration
		controller.capture_timer = 0.0
		controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)
	else:
		_flee_timer = 0.0


func update(delta: float) -> void:
	if controller == null:
		return

	_flee_timer -= delta
	var player := _get_player()
	if player != null:
		var offset := controller.global_position - player.global_position
		offset.y = 0.0
		if offset.length_squared() > 0.0001:
			var flee_velocity := offset.normalized() * controller.flee_speed
			controller.steer_toward(flee_velocity, delta, controller.acceleration)
		else:
			controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
	else:
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)

	if _flee_timer <= 0.0:
		_change_state(&"PATROL")


func exit() -> void:
	if controller != null:
		controller.capture_timer = 0.0
