## ChaseState - Enemy behavior when actively pursuing the player.
## Uses NavigationAgent3D when available for intelligent pathfinding.

class_name ChaseState
extends EnemyState


func enter() -> void:
	if controller != null:
		controller.emit_signal("enemy_alert", "CHASE")


func update(delta: float) -> void:
	if controller == null:
		return
	
	var player: CharacterBody3D = _get_player()
	if not is_instance_valid(player):
		_change_state(&"SEARCHING")
		controller.suspicion_timer = 3.0
		return
	
	controller.last_known_position = player.global_position
	controller._last_seen_position = player.global_position
	
	# Check if lost sight of player
	if not _can_see_player() and controller.global_position.distance_to(player.global_position) > controller.sight_distance:
		_change_state(&"SEARCHING")
		controller.suspicion_timer = 5.0
		return
	
	# Chase the player using NavigationAgent3D
	if controller._navigation_agent != null:
		controller.set_navigation_target(player.global_position)
		var next_point: Vector3 = controller.get_next_path_point()
		if next_point != Vector3.ZERO:
			var to_target: Vector3 = (next_point - controller.global_position).normalized()
			var target_vel: Vector3 = to_target * controller.chase_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
		else:
			# Direct chase if no path
			var to_target: Vector3 = (player.global_position - controller.global_position).normalized()
			var target_vel: Vector3 = to_target * controller.chase_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	else:
		# Direct chase without navigation
		var to_target: Vector3 = (player.global_position - controller.global_position).normalized()
		var target_vel: Vector3 = to_target * controller.chase_speed
		controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
		controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
	
	controller.move_and_slide()
	
	# Check capture
	if controller.global_position.distance_to(player.global_position) <= controller.capture_range:
		controller.capture_timer += delta
		if controller.capture_timer >= controller.capture_delay:
			controller.emit_signal("enemy_captured", player)
			_change_state(&"FLEE")
	else:
		controller.capture_timer = 0.0


func exit() -> void:
	if controller != null:
		controller.capture_timer = 0.0
