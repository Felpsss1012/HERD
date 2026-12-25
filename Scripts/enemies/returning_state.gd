## ReturningState - Enemy behavior when returning to patrol origin after searching.
## Navigates back to patrol origin and resumes patrolling.

class_name ReturningState
extends EnemyState


## Maximum time to return before forcing patrol (seconds).
@export var max_return_time: float = 10.0
var _return_timer: float = 0.0


func enter() -> void:
	_return_timer = max_return_time
	if controller != null:
		controller.velocity = Vector3.ZERO
		controller.emit_signal("enemy_alert", "RETURNING")
		# Navigate back to patrol origin
		controller.set_navigation_target(controller.patrol_origin)


func update(delta: float) -> void:
	if controller == null:
		return
	
	# Check for player detection (can re-engage)
	if _can_see_player():
		_change_state(&"CHASE")
		return
	
	# Also check perception
	if controller._perception_level >= controller.suspicion_threshold:
		_change_state(&"SUSPICION")
		return
	
	_return_timer -= delta
	
	# Move back to patrol origin using NavigationAgent3D
	if controller._navigation_agent != null:
		var next_point := controller.get_next_path_point()
		if next_point != Vector3.ZERO:
			var to_target: Vector3 = (next_point - controller.global_position).normalized()
			var target_vel := to_target * controller.return_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	else:
		var to_target := (controller.patrol_origin - controller.global_position).normalized()
		var distance := controller.global_position.distance_to(controller.patrol_origin)
		
		if distance < 1.0:
			controller.velocity = Vector3.ZERO
		else:
			var target_vel := to_target * controller.return_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	
	controller.move_and_slide()
	
	# Check if reached patrol origin
	var distance_to_origin: float = controller.global_position.distance_to(controller.patrol_origin)
	if distance_to_origin < 2.0 or _return_timer <= 0.0:
		_change_state(&"PATROL")
