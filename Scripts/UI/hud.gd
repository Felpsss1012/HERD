class_name HUDController
extends Control

## Controlador do HUD (Heads-Up Display).
## Atualiza barras de vida, estado do jogador e prompts de interação.

signal player_state_changed(state: StringName)
signal health_changed(current: int, max: int)
signal interaction_prompt_changed(text: String)

@export var max_health: int = 100
@export var dodge_cooldown: float = 1.5

var current_health: int = 100
var is_crouching: bool = false
var is_sprinting: bool = false
var is_dodging: bool = false

var player: CharacterBody3D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.movement_state_changed.connect(_on_movement_state_changed)

func _process(delta: float) -> void:
	if not player:
		return
	_update_player_status(delta)

func set_health(value: int) -> void:
	current_health = clamp(value, 0, max_health)
	_update_health_display()

func _update_health_display() -> void:
	var bar := %HealthBar
	if bar:
		bar.value = current_health

func _on_movement_state_changed(old_state: StringName, new_state: StringName) -> void:
	_update_state_indicators(new_state)
	_update_status_text(new_state)

func _update_state_indicators(state: StringName) -> void:
	if has_node("CrouchIcon"):
		%CrouchIcon.visible = (state == &"CROUCH")
	if has_node("SprintIcon"):
		%SprintIcon.visible = (state == &"RUN")
	if has_node("DodgeIcon"):
		%DodgeIcon.visible = (state == &"DODGE")
	if has_node("InteractionPrompt"):
		%InteractionPrompt.visible = false

func _update_status_text(state: StringName) -> void:
	var text := ""
	match state:
		&"IDLE": text = "Status: Observando"
		&"WALK": text = "Status: Movendo-se"
		&"RUN": text = "Status: Correndo"
		&"CROUCH": text = "Status: Agachado"
		&"DODGE": text = "Status: Esquivando"
	if has_node("StatusText"):
		%StatusText.text = text

func _update_player_status(delta: float) -> void:
	if is_dodging and player:
		var cooldown_timer = player.get_dodge_cooldown_remaining()
		if has_node("DodgeTimer"):
			%DodgeTimer.value = 1.0 - (cooldown_timer / dodge_cooldown)
		if has_node("DodgeIcon"):
			%DodgeIcon.modulate.a = lerp(%DodgeIcon.modulate.a, 0.5, delta * 10)
	else:
		if has_node("DodgeTimer"):
			%DodgeTimer.value = 0
		if has_node("DodgeIcon"):
			%DodgeIcon.modulate.a = 0.5

func show_interaction_prompt(text: String) -> void:
	if has_node("InteractionPrompt"):
		%InteractionPrompt.text = text
		%InteractionPrompt.visible = true

func hide_interaction_prompt() -> void:
	if has_node("InteractionPrompt"):
		%InteractionPrompt.visible = false
