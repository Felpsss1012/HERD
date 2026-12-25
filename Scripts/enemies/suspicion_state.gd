## SuspicionState - Enemy behavior when suspicious of player location.
## Turns toward last known position and may detect player visually.

class_name SuspicionState
extends EnemyState


## Maximum time to stay in suspicion before returning to patrol (seconds).
@export var max_suspicion_time: float = 5.0
var _suspicion_timer: float = 0.0


func enter() -> void:
	_suspicion_timer = max_suspicion_time
	if controller != null:
		controller.velocity = Vector3.ZERO
		controller.emit_signal("enemy_alert", "SUSPICION")


func update(delta: float) -> void:
	if controller == null:
		return
	
	# Check for direct player detection
	if _can_see_player():
		_change_state(&"CHASE")
		return
	
	_suspicion_timer -= delta
	
	# Turn to face last known position
	if controller.last_known_position != Vector3.ZERO:
		_turn_toward(controller.last_known_position, delta)
	
	# Timeout - return to patrol
	if _suspicion_timer <= 0.0:
		_change_state(&"PATROL")


func _turn_toward(target_pos: Vector3, delta: float) -> void:
	var direction: Vector3 = (target_pos - controller.global_position).normalized()
	direction.y = 0.0
	if direction.length_squared() > 0.01:
		var target_rotation := atan2(direction.x, direction.z)
		controller.rotation.y = lerp_angle(controller.rotation.y, target_rotation, 5.0 * delta)


func exit() -> void:
	pass
