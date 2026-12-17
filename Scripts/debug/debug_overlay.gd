extends CanvasLayer
## Painel de diagnóstico temporário da locomoção (PROMPT 003.2).
##
## Ativação: F3 (tecla não usada pelo gameplay) — alterna visibilidade.
## Começa oculto e só existe em builds de depuração (`OS.is_debug_build()`).
##
## Não interfere no gameplay: a camada não captura mouse, o painel usa
## `MOUSE_FILTER_IGNORE` e nenhum evento de entrada é consumido. Apenas lê
## estado público do Player (`velocity`, `movement_state`, `is_on_floor`,
## `can_dodge`, `get_dodge_cooldown_remaining`,
## `get_target_horizontal_speed`) e o Input global.
##
## Atualização a cada `REFRESH_INTERVAL` segundos (Timer), e não a cada
## quadro. O Timer só roda enquanto o painel está visível.
##
## Para remover futuramente: apague o nó "DebugOverlay" de
## Scenes/core/main.tscn (e este script, se desejado). Nada mais depende
## dele. Para desativar sem remover: mantenha o nó, pois ele já se desativa
## sozinho fora de builds de depuração.

const TOGGLE_KEY: Key = KEY_F3
const REFRESH_INTERVAL: float = 0.2

@export_group("Referência")
## Caminho do CharacterBody3D do protagonista.
@export var player_path: NodePath

var _player: Player
var _label: Label
var _timer: Timer
var _panel_visible: bool = false


func _ready() -> void:
	if not OS.is_debug_build():
		# Painel indisponível em builds finais.
		queue_free()
		return

	_player = get_node_or_null(player_path) as Player
	_build_ui()
	visible = false

	_timer = Timer.new()
	_timer.name = "RefreshTimer"
	_timer.wait_time = REFRESH_INTERVAL
	_timer.one_shot = false
	_timer.timeout.connect(_refresh)
	add_child(_timer)


func _unhandled_input(event: InputEvent) -> void:
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if key_event.keycode != TOGGLE_KEY and key_event.physical_keycode != TOGGLE_KEY:
		return

	_panel_visible = not _panel_visible
	visible = _panel_visible
	if _panel_visible:
		_refresh()
		_timer.start()
	else:
		_timer.stop()


func _build_ui() -> void:
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.position = Vector2(12.0, 12.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.07, 0.72)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 8)

	_label = Label.new()
	_label.name = "Text"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_color_override("font_color", Color(0.92, 0.96, 0.88))

	margin.add_child(_label)
	panel.add_child(margin)
	add_child(panel)


func _refresh() -> void:
	if _label == null:
		return

	if _player == null:
		_label.text = "HERD — diagnóstico (F3)\nPlayer não encontrado."
		return

	var horizontal_speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	var state_name: String = Player.MovementState.keys()[_player.movement_state]
	var cooldown_remaining: float = _player.get_dodge_cooldown_remaining()

	var lines: PackedStringArray = [
		"HERD — diagnóstico (F3)",
		"Estado: %s" % state_name,
		(
			"Velocidade: %.2f u/s (alvo %.2f)"
			% [horizontal_speed, _player.get_target_horizontal_speed()]
		),
		"No chão: %s" % _yes_no(_player.is_on_floor()),
		"Altura colisor: %.2f" % _player.get_collider_height(),
		(
			"Agachado físico: %s | forçado: %s"
			% [
				_yes_no(_player.is_physically_crouched()),
				_yes_no(_player.is_forced_crouched()),
			]
		),
		(
			"Shift físico: %s | ação sprint: %s"
			% [
				_yes_no(Input.is_physical_key_pressed(KEY_SHIFT)),
				_yes_no(Input.is_action_pressed(&"sprint")),
			]
		),
		(
			"Ctrl físico: %s | ação crouch: %s"
			% [
				_yes_no(Input.is_physical_key_pressed(KEY_CTRL)),
				_yes_no(Input.is_action_pressed(&"crouch")),
			]
		),
		(
			"Espaço físico: %s | ação dodge: %s"
			% [
				_yes_no(Input.is_physical_key_pressed(KEY_SPACE)),
				_yes_no(Input.is_action_pressed(&"dodge")),
			]
		),
		"Esquiva disponível: %s" % _yes_no(_player.can_dodge()),
		"Cooldown: %.2f s" % cooldown_remaining,
	]
	_label.text = "\n".join(lines)


func _yes_no(value: bool) -> String:
	return "sim" if value else "não"
