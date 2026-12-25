## SearchingState - Enemy behavior when searching for the player after losing sight.
## Moves between search points in a pattern around last known position.

class_name SearchingState
extends EnemyState


## Maximum time to search before returning to patrol (seconds).
@export var max_search_time: float = 8.0
var _search_timer: float = 0.0
var _search_points: Array[Vector3] = []
var _current_search_index: int = 0
var _wait_at_point_timer: float = 0.0


func enter() -> void:
	_search_timer = max_search_time
	_current_search_index = 0
	_wait_at_point_timer = 0.0
	_search_points = _generate_search_points()
	
	if controller != null:
		controller.velocity = Vector3.ZERO
		controller.emit_signal("enemy_alert", "SEARCHING")
		# Set initial search target
		if _search_points.size() > 0:
			controller.set_navigation_target(_search_points[0])


func update(delta: float) -> void:
	if controller == null:
		return
	
	# Check for player detection
	if _can_see_player():
		_change_state(&"CHASE")
		return
	
	_search_timer -= delta
	
	# Search pattern: move between search points
	if _search_points.size() > 0:
		_perform_search(delta)
	
	# Timeout - return to patrol origin
	if _search_timer <= 0.0:
		_change_state(&"RETURNING")


func _generate_search_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	var center: Vector3 = controller.last_known_position
	
	if center == Vector3.ZERO:
		center = controller.global_position
	
	# Generate search points in a spiral pattern around last known position
	var num_points := 8
	var radius := 5.0
	
	for i in range(num_points):
		var angle := (i / num_points) * TAU
		var r := radius * (0.5 + 0.5 * (i / num_points))  # Spiral outward
		var point: Vector3 = center + Vector3(sin(angle), 0, -cos(angle)) * r
		points.append(point)
	
	return points


func _perform_search(delta: float) -> void:
	if _current_search_index >= _search_points.size():
		return
	
	var target := _search_points[_current_search_index]
	var distance: float = controller.global_position.distance_to(target)
	
	if distance < 2.0:
		# Reached search point, wait a bit
		if _wait_at_point_timer <= 0.0:
			_wait_at_point_timer = 1.0
			_current_search_index += 1
			
			# Set next search target
			if _current_search_index < _search_points.size():
				controller.set_navigation_target(_search_points[_current_search_index])
		else:
			_wait_at_point_timer -= delta
			controller.velocity = Vector3.ZERO
			controller.move_and_slide()
		return
	
	# Move toward current search point using NavigationAgent3D
	if controller._navigation_agent != null:
		var next_point: Vector3 = controller.get_next_path_point()
		if next_point != Vector3.ZERO:
			var to_target: Vector3 = (next_point - controller.global_position).normalized()
			var target_vel: Vector3 = to_target * controller.investigate_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	else:
		var to_target := (target - controller.global_position).normalized()
		var target_vel := to_target * controller.investigate_speed
		controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
		controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	
	controller.move_and_slide()
