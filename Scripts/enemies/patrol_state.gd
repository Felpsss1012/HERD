## PatrolState - Enemy behavior when patrolling waypoint routes.
## Handles movement between patrol points, waiting, and detection checks.

class_name PatrolState
extends EnemyState


## Time to wait at each patrol point (seconds).
@export var wait_time: float = 1.5
var _wait_timer: float = 0.0


func enter() -> void:
	_wait_timer = 0.0
	if controller != null:
		controller.velocity = Vector3.ZERO


func update(delta: float) -> void:
	if controller == null:
		return
	
	# Check for player detection
	if _can_see_player():
		_change_state(&"CHASE")
		return
	
	# Check for suspicion timer (triggered by external events)
	if controller.suspicion_timer > 0.0:
		_change_state(&"SUSPICION")
		return
	
	_move_along_patrol(delta)


func check_transitions() -> StringName:
	return &""


func _move_along_patrol(delta: float) -> void:
	if controller.patrol_points.is_empty():
		return
	
	var target: Vector3 = controller.patrol_points[controller.patrol_point_index]
	var to_target: Vector3 = (target - controller.global_position).normalized()
	var distance: float = controller.global_position.distance_to(target)
	
	if distance < 0.5:
		if _wait_timer <= 0.0:
			_wait_timer = wait_time
			controller.patrol_point_index = (controller.patrol_point_index + 1) % controller.patrol_points.size()
		else:
			_wait_timer -= delta
		return
	
	var target_vel: Vector3 = to_target * controller.patrol_speed
	controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.deceleration * delta)
	controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.deceleration * delta)
	controller.move_and_slide()


func exit() -> void:
	pass
