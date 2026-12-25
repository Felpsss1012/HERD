## AlertState - Enemy behavior when alerted to player presence.

class_name AlertState
extends EnemyState


## Maximum time to stay in alert before returning to suspicion (seconds).
@export var max_alert_time: float = 8.0
var _alert_timer: float = 0.0


func enter() -> void:
	_alert_timer = max_alert_time
	if controller != null:
		controller.velocity = Vector3.ZERO
		controller.emit_signal("enemy_alert", "ALERT")


func update(delta: float) -> void:
	if controller == null:
		return
	
	if _can_see_player():
		_change_state(&"CHASE")
		return
	
	_alert_timer -= delta
	
	# Move toward last known position
	if controller.last_known_position != Vector3.ZERO:
		var to_target: Vector3 = (controller.last_known_position - controller.global_position).normalized()
		var distance: float = controller.global_position.distance_to(controller.last_known_position)
		
		if distance < 1.0:
			controller.velocity = Vector3.ZERO
		else:
			var target_vel := to_target * controller.walk_speed
			controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.acceleration * delta)
			controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.acceleration * delta)
		
		controller.move_and_slide()
	
	if _alert_timer <= 0.0:
		_change_state(&"SUSPICION")


func exit() -> void:
	pass
