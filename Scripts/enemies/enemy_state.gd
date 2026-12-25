## Base class for enemy states using the State Pattern.
## Provides common interface and shared functionality for all enemy states.

class_name EnemyState
extends RefCounted

## The enemy controller that owns this state.
var controller: EnemyController

## Called when entering this state.
func enter() -> void:
	pass

## Called every physics frame while in this state.
## @param delta Time since last frame
func update(delta: float) -> void:
	pass


## Called when exiting this state.
func exit() -> void:
	pass


## Checks if this state should transition to another state.
## Returns the name of the next state, or empty string to stay.
func check_transitions() -> StringName:
	return &""


## Helper to get the player node from the scene.
func _get_player() -> CharacterBody3D:
	if controller == null:
		return null
	var players: Array[Node] = controller.get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0] as CharacterBody3D


## Checks if the player is currently visible to the enemy.
## Uses the controller's vision cone and raycast detection.
func _can_see_player() -> bool:
	if controller == null:
		return false
	return controller._can_see_player()


## Gets the current visibility ratio of the player (0.0 to 1.0).
func _get_visibility_ratio() -> float:
	if controller == null:
		return 0.0
	var player := _get_player()
	if player == null:
		return 0.0
	return controller.get_visibility_ratio(player)


## Changes the enemy's state via the controller.
func _change_state(new_state: StringName) -> void:
	if controller != null:
		controller.change_state(new_state)

func _move_and_slide() -> void:
	if controller == null:
		return
	controller.move_and_slide()

func _set_velocity(vel: Vector3) -> void:
	if controller == null:
		return
	controller.linear_velocity = vel

func _get_velocity() -> Vector3:
	if controller == null:
		return Vector3.ZERO
	return controller.linear_velocity
