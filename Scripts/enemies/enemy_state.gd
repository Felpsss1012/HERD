## Base dos estados do inimigo (State Pattern).
## O controlador centraliza percepção, gravidade e o único `move_and_slide()`.

class_name EnemyState
extends RefCounted

var controller: EnemyController


func enter() -> void:
	pass


func update(_delta: float) -> void:
	pass


func exit() -> void:
	pass


func check_transitions() -> StringName:
	return &""


func _get_player() -> CharacterBody3D:
	if controller == null:
		return null
	return controller._get_player()


## Visão em cache, atualizada pelo controlador em `vision_check_frequency`.
func _can_see_player() -> bool:
	if controller == null:
		return false
	return controller._has_line_of_sight


func _get_visibility_ratio() -> float:
	if controller == null:
		return 0.0
	var player := _get_player()
	if player == null:
		return 0.0
	return controller.get_visibility_ratio(player)


func _change_state(new_state: StringName) -> void:
	if controller != null:
		controller.change_state(new_state)


func _set_velocity(vel: Vector3) -> void:
	if controller != null:
		controller.velocity = vel


func _get_velocity() -> Vector3:
	if controller == null:
		return Vector3.ZERO
	return controller.velocity


func _move_and_slide() -> void:
	if controller != null:
		controller.move_and_slide()
