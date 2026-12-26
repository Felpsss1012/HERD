## SuspicionState - para, observa e encara a última posição conhecida.
## O controlador promove a CHASE quando a percepção acumulada atinge o limiar.

class_name SuspicionState
extends EnemyState


func enter() -> void:
	if controller == null:
		return
	if controller.suspicion_timer <= 0.0:
		controller.suspicion_timer = 3.0
	controller.steer_toward(Vector3.ZERO, 1.0, controller.deceleration)


func update(delta: float) -> void:
	if controller == null:
		return

	controller.steer_toward(Vector3.ZERO, delta, controller.deceleration)
	if controller.last_known_position != Vector3.ZERO:
		controller.face_point(controller.last_known_position, delta)

	controller.suspicion_timer -= delta
	if controller.suspicion_timer <= 0.0:
		_change_state(&"PATROL")
