## ChaseState - persegue o player enquanto o controlador mantiver a visão.
## Ao alcançar `capture_range` por `capture_delay`, emite `enemy_captured` e foge.

class_name ChaseState
extends EnemyState


func enter() -> void:
	if controller == null:
		return
	controller.capture_timer = 0.0
	var player := _get_player()
	if player != null:
		controller.set_navigation_target(player.global_position)


func update(delta: float) -> void:
	if controller == null:
		return

	var player := _get_player()
	if player == null:
		controller.capture_timer = 0.0
		_change_state(&"SEARCHING")
		return

	var target := player.global_position
	controller.last_known_position = target
	controller._last_seen_position = target
	var distance := controller.horizontal_distance_to(target)

	if distance <= controller.capture_range:
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		if distance > 0.05:
			controller.face_point(target, delta)
		controller.capture_timer += delta
		if controller.capture_timer >= controller.capture_delay:
			controller.capture_timer = 0.0
			controller.enemy_captured.emit(player)
			_change_state(&"FLEE")
		return

	controller.capture_timer = 0.0
	if not controller.move_along_navigation(target, controller.chase_speed, delta):
		controller.move_toward_point(target, controller.chase_speed, delta)


func exit() -> void:
	if controller != null:
		controller.capture_timer = 0.0
