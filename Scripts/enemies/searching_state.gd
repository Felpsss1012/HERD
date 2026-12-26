## SearchingState - procura o player ao redor da última posição conhecida.

class_name SearchingState
extends EnemyState

var _search_timer: float = 0.0
var _search_points: Array[Vector3] = []
var _current_search_index: int = 0
var _wait_at_point_timer: float = 0.0


func enter() -> void:
	_search_timer = controller.max_search_time if controller != null else 0.0
	_current_search_index = 0
	_wait_at_point_timer = 0.0
	_search_points = _generate_search_points()
	if controller != null:
		controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)
		if not _search_points.is_empty():
			controller.set_navigation_target(_search_points[0])


func update(delta: float) -> void:
	if controller == null:
		return

	_search_timer -= delta

	if _wait_at_point_timer > 0.0:
		_wait_at_point_timer -= delta
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
	else:
		_perform_search(delta)

	if _search_timer <= 0.0:
		_change_state(&"RETURNING")


func _generate_search_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	var center: Vector3 = controller.last_known_position
	if center == Vector3.ZERO:
		center = controller.global_position
	center.y = controller.global_position.y

	var num_points := 8
	for i in range(num_points):
		var sector := float(i) / float(num_points)
		var angle := TAU * sector
		var radius := 2.5 + 1.5 * float(i % 2)
		points.append(center + Vector3(sin(angle), 0.0, cos(angle)) * radius)
	return points


func _perform_search(delta: float) -> void:
	if _current_search_index >= _search_points.size():
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		return

	var target: Vector3 = _search_points[_current_search_index]
	if controller.horizontal_distance_to(target) <= 1.0:
		_wait_at_point_timer = 1.0
		_current_search_index += 1
		if _current_search_index < _search_points.size():
			controller.set_navigation_target(_search_points[_current_search_index])
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		return

	if not controller.move_along_navigation(target, controller.investigate_speed, delta):
		controller.move_toward_point(target, controller.investigate_speed, delta)
