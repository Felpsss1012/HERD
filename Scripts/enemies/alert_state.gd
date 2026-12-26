## AlertState - investiga a posição informada (ex.: viu um cadáver/ouviu algo).

class_name AlertState
extends EnemyState

var _alert_timer: float = 0.0


func enter() -> void:
	_alert_timer = controller.max_investigate_time if controller != null else 0.0
	if controller != null:
		controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)


func update(delta: float) -> void:
	if controller == null:
		return

	_alert_timer -= delta
	var target: Vector3 = controller.last_known_position
	if target != Vector3.ZERO and controller.horizontal_distance_to(target) > controller.arrival_radius:
		if not controller.move_along_navigation(target, controller.investigate_speed, delta):
			controller.move_toward_point(target, controller.investigate_speed, delta)
	else:
		controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
		if target != Vector3.ZERO:
			controller.face_point(target, delta)

	if _alert_timer <= 0.0:
		controller.suspicion_timer = 3.0
		_change_state(&"SUSPICION")
