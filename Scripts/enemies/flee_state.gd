## Flee state for enemy behavior.
## Enemy flees after capturing the player, then returns to patrol.

class_name FleeState
extends EnemyState


## Time to stay in flee state before returning to patrol (seconds).
@export var flee_duration: float = 3.0
var _flee_timer: float = 0.0


func enter() -> void:
	_flee_timer = flee_duration
	if controller != null:
		controller.velocity = Vector3.ZERO
		controller.emit_signal("enemy_alert", "FLEE")


func update(delta: float) -> void:
	if controller == null:
		return
	
	# Flee from player
	var player: CharacterBody3D = _get_player()
	if is_instance_valid(player):
		_flee_from_player(player, delta)
	
	_flee_timer -= delta
	
	if _flee_timer <= 0.0:
		_change_state(&"PATROL")


## Flee away from the player.
## Calculates direction opposite to the player and applies movement.
func _flee_from_player(player: CharacterBody3D, delta: float) -> void:
	if player == null:
		return
	
	# Calculate flee direction (opposite of direction to player)
	var to_player: Vector3 = (player.global_position - controller.global_position).normalized()
	var flee_direction: Vector3 = -to_player
	flee_direction.y = 0.0  # Keep horizontal movement only
	
	# Use flee_speed if available, otherwise fall back to chase_speed
	var flee_speed: float = controller.flee_speed if controller.has("flee_speed") else controller.chase_speed
	
	var target_vel: Vector3 = flee_direction * flee_speed
	controller.velocity.x = move_toward(controller.velocity.x, target_vel.x, controller.deceleration * delta)
	controller.velocity.z = move_toward(controller.velocity.z, target_vel.z, controller.deceleration * delta)
	
	controller.move_and_slide()


func check_transitions() -> StringName:
	return &""


func exit() -> void:
	if controller != null:
		controller.capture_timer = 0.0
