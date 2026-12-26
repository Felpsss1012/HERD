## ReturningState - volta à origem da patrulha e retoma PATROL.

class_name ReturningState
extends EnemyState

var _return_timer: float = 0.0


func enter() -> void:
	_return_timer = controller.max_return_time if controller != null else 0.0
	if controller != null:
		controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)
		controller.set_navigation_target(controller.patrol_origin)


func update(delta: float) -> void:
	if controller == null:
		return

	_return_timer -= delta
	var origin: Vector3 = controller.patrol_origin
	if (
		controller.horizontal_distance_to(origin) <= controller.arrival_radius
		or _return_timer <= 0.0
	):
		_change_state(&"PATROL")
		return

	if not controller.move_along_navigation(origin, controller.return_speed, delta):
		controller.move_toward_point(origin, controller.return_speed, delta)
