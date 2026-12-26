## PatrolState - patrulha entre waypoints, com espera em cada ponto.

class_name PatrolState
extends EnemyState

var _wait_timer: float = 0.0


func enter() -> void:
	_wait_timer = 0.0
	if controller != null:
		controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)


func update(delta: float) -> void:
	if controller == null:
		return

	if _wait_timer > 0.0:
		_wait_timer -= delta
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		return

	if controller.patrol_points.is_empty():
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		return

	var count := controller.patrol_points.size()
	controller.patrol_point_index = clampi(controller.patrol_point_index, 0, count - 1)
	var target: Vector3 = controller.patrol_points[controller.patrol_point_index]

	if controller.horizontal_distance_to(target) <= controller.arrival_radius:
		_wait_timer = controller.patrol_wait_time
		controller.patrol_point_index = (controller.patrol_point_index + 1) % count
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		return

	if not controller.move_along_navigation(target, controller.patrol_speed, delta):
		controller.move_toward_point(target, controller.patrol_speed, delta)
