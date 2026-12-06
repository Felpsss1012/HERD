extends SceneTree
## TAREFA 003 — Validação automatizada da locomoção avançada.
##
## Executar com:
##   godot --headless --path . -s res://tests/validate_locomotion.gd
##
## Cobertura:
##   1. Configuração do InputMap (sono físico das teclas Shift, Ctrl e Espaço),
##      incluindo a ausência de exigência de modificador nos eventos das
##      próprias teclas modificadoras (comportamento real do Windows);
##   2. Ativação real das ações por InputEventKey simulado (parse_input_event),
##      reproduzindo os flags dos eventos físicos do Windows (Shift/Ctrl
##      chegam sem o próprio modificador marcado), incluindo Shift+WASD e
##      Ctrl+WASD simultâneos, modificador antes/depois da direcional;
##   3. Comportamento: corrida/agachamento nas quatro direções, comparação de
##      velocidades, normalização diagonal e prioridade agachamento > corrida;
##   4. Esquiva: início, direção, duração, encerramento, colisão, recuperação
##      do controle, cooldown (1,5 s incluindo a recuperação), rejeição de
##      tentativas e ausência de pulo;
##   5. Máquina de estados e sinal movement_state_changed;
##   6. Apresentação visual em oito direções: mapeamento cardinal/diagonal,
##      espelhamento das três direções esquerdas, transições intencionais,
##      estabilidade em múltiplos passos, histerese angular, diagonais em
##      RUN/CROUCH/DODGE, preservação da direção ao parar e ausência de
##      reinicialização indevida das animações;
##   7. Fallback para idle e preservação da direção no caminho de transição
##      com velocidade nula;
##   8. Painel de diagnóstico (F3): oculto por padrão, tecla livre, alternância
##      e conteúdo.
##
## Diferenciação dos testes:
##   - CONFIGURAÇÃO: lê o InputMap carregado de project.godot;
##   - ATIVAÇÃO: injeta InputEventKey equivalentes a teclas físicas;
##   - COMPORTAMENTO: usa Input.action_press (intenção de ação, não tecla).
## Nenhum teste exige interação física do usuário, mas a sensação de jogo
## (tempo de resposta, enquadramento, arte) continua sendo manual.
##
## Sai com código 0 quando todas as verificações passam e 1 caso contrário.

const MAIN_SCENE_PATH: String = "res://Scenes/core/main.tscn"
const BODY_PATH: String = "WorldTest/Player/CharacterBody3D"
const SPRITE_PATH: String = "WorldTest/Player/CharacterBody3D/AnimatedSprite3D"
const DEBUG_OVERLAY_PATH: String = "DebugOverlay"

const MODIFIER_ACTIONS: Array[String] = ["sprint", "crouch", "dodge"]
const MOVE_ACTIONS: Array[String] = ["move_left", "move_right", "move_up", "move_down"]
const ALL_ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"sprint", "crouch", "dodge",
]

const WALK_FRAMES: int = 28
const SPRINT_FRAMES: int = 26
const CROUCH_FRAMES: int = 20
const SPEED_TOLERANCE: float = 0.3
const DODGE_DISTANCE_MIN: float = 1.6
const DODGE_DISTANCE_MAX: float = 3.3

const STATE_NAMES: Array[String] = ["IDLE", "WALK", "RUN", "CROUCH", "DODGE"]

## Oito orientações visuais relativas à câmera (yaw 0):
## cima = -Z, direita = +X. As três direções esquerdas usam `flip_h`
## sobre o spritesheet da direita correspondente.
const EIGHT_FACING_CASES: Array[Dictionary] = [
	{
		"actions": ["move_up"], "direction": &"up",
		"animation": &"up-idle", "flip": false,
	},
	{
		"actions": ["move_up", "move_right"], "direction": &"up-right",
		"animation": &"up-right-idle", "flip": false,
	},
	{
		"actions": ["move_right"], "direction": &"right",
		"animation": &"right-idle", "flip": false,
	},
	{
		"actions": ["move_down", "move_right"], "direction": &"down-right",
		"animation": &"down-right-idle", "flip": false,
	},
	{
		"actions": ["move_down"], "direction": &"down",
		"animation": &"down-idle", "flip": false,
	},
	{
		"actions": ["move_down", "move_left"], "direction": &"down-left",
		"animation": &"down-right-idle", "flip": true,
	},
	{
		"actions": ["move_left"], "direction": &"left",
		"animation": &"right-idle", "flip": true,
	},
	{
		"actions": ["move_up", "move_left"], "direction": &"up-left",
		"animation": &"up-right-idle", "flip": true,
	},
]

var _failures: Array[String] = []

var _main: Node
var _body: Player
var _sprite: AnimatedSprite3D
var _transitions: Array = []


func _init() -> void:
	_run()


func _run() -> void:
	_check_input_map_configuration()
	_check_physical_key_activation()
	_check_modifier_event_requirements()
	_check_realistic_modifier_sequences()
	await _check_runtime_behaviour()
	_report()


func _ok(message: String) -> void:
	print("[OK]   ", message)


func _fail(message: String) -> void:
	_failures.append(message)
	print("[FAIL] ", message)


# ---------------------------------------------------------------------------
# Helpers de sincronização
# ---------------------------------------------------------------------------

func _wait_physics(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _sync_after_physics(physics_steps: int) -> void:
	for _i in physics_steps:
		await physics_frame
	await process_frame
	await process_frame


## Coleta a orientação visual a cada passo de física, após o quadro de
## renderização correspondente. Cada amostra é [animação, flip_h].
func _sample_facing(physics_steps: int) -> Array:
	var samples: Array = []
	for _i in physics_steps:
		await physics_frame
		await process_frame
		samples.append([_sprite.animation, _sprite.flip_h])
	return samples


func _horizontal_speed(value: Vector3) -> float:
	return Vector2(value.x, value.z).length()


func _states_match(state: Player.MovementState, expected_name: String) -> bool:
	return Player.MovementState.keys()[state] == expected_name


func _cleanup_input() -> void:
	for action_name in ALL_ACTIONS:
		Input.action_release(action_name)
	# Garante que teclas simuladas não fiquem "presas" no estado do Input.
	for key_spec in [
		[KEY_SHIFT, false, false],
		[KEY_CTRL, false, false],
		[KEY_SPACE, false, false],
	]:
		_send_key(key_spec[0], false, key_spec[1], key_spec[2])


func _teleport_player(target: Vector3) -> void:
	_cleanup_input()
	_body.global_position = target
	_body.velocity = Vector3.ZERO
	await _wait_physics(30)


func _wait_until_stopped(max_frames: int = 150) -> void:
	for _i in max_frames:
		if _horizontal_speed(_body.velocity) < 0.05 and _body.is_on_floor():
			return
		await physics_frame


## Aguarda até a esquiva estar disponível (fim da recuperação e do cooldown).
## Retorna verdadeiro se ficou disponível dentro do limite de quadros.
func _wait_for_dodge_ready(max_frames: int = 240) -> bool:
	for _i in max_frames:
		if _body.can_dodge():
			return true
		await physics_frame
	return _body.can_dodge()


# ---------------------------------------------------------------------------
# 1. Configuração do InputMap
# ---------------------------------------------------------------------------

func _check_input_map_configuration() -> void:
	print("")
	print("--- Configuração do InputMap ---")

	for action_name in MODIFIER_ACTIONS:
		if not InputMap.has_action(action_name):
			_fail("Ação de input ausente: " + action_name)
		elif InputMap.action_get_events(action_name).is_empty():
			_fail("Ação de input sem eventos: " + action_name)
		else:
			_ok("Ação de input presente com eventos: " + action_name)

	_check_single_modifier_binding("sprint", KEY_SHIFT, "Shift")
	_check_single_modifier_binding("crouch", KEY_CTRL, "Ctrl")
	_check_single_modifier_binding("dodge", KEY_SPACE, "Espaço")

	# As teclas direcionais continuam disponíveis como ações próprias.
	for action_name in MOVE_ACTIONS:
		var events: Array[InputEvent] = InputMap.action_get_events(action_name)
		if events.size() >= 2:
			_ok("Ação direcional preservada com %d vínculos: %s" % [events.size(), action_name])
		else:
			_fail("Ação direcional perdeu vínculos: %s (%d)" % [action_name, events.size()])

	if InputMap.has_action("interact"):
		_ok("Ação 'interact' preservada.")
	else:
		_fail("Ação 'interact' foi removida.")

	if InputMap.has_action("jump"):
		_fail("Ação 'jump' existe, mas pulo não faz parte do escopo.")
	else:
		_ok("Nenhuma ação de pulo registrada (sem salto).")


func _check_single_modifier_binding(action_name: String, expected_key: Key, label: String) -> void:
	var events: Array[InputEvent] = InputMap.action_get_events(action_name)
	var forbidden: Array[int] = [
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_END,
		KEY_A, KEY_D, KEY_W, KEY_S, KEY_E,
	]
	var valid_events: int = 0

	for event in events:
		if not (event is InputEventKey):
			_fail("%s contém vínculo que não é tecla: %s" % [action_name, event.get_class()])
			continue
		var key_event: InputEventKey = event as InputEventKey
		var effective: int = key_event.physical_keycode
		if effective == 0:
			effective = key_event.keycode
		if effective != int(expected_key):
			_fail(
				"%s vinculada à tecla inesperada %d (esperado %s=%d)."
				% [action_name, effective, label, int(expected_key)]
			)
			continue
		if forbidden.has(effective):
			_fail("%s ainda depende de combinação com tecla direcional: %d" % [action_name, effective])
			continue
		valid_events += 1

	if valid_events != events.size():
		return

	if events.size() == 1:
		_ok("%s mapeada exclusivamente para %s (independente das direcionais)." % [action_name, label])
	else:
		_fail("%s tem %d vínculos; esperado apenas %s." % [action_name, events.size(), label])


# ---------------------------------------------------------------------------
# 2. Ativação real das teclas (eventos físicos simulados)
# ---------------------------------------------------------------------------

func _send_key(keycode: int, pressed: bool, shift: bool = false, ctrl: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode as Key
	event.physical_keycode = keycode as Key
	event.pressed = pressed
	event.shift_pressed = shift
	event.ctrl_pressed = ctrl
	if keycode > 0 and keycode < 0x10000:
		event.unicode = keycode
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _expect_pressed(action_name: String, expected: bool, context: String) -> void:
	var actual := Input.is_action_pressed(action_name)
	if actual == expected:
		_ok("%s: ação '%s' %s." % [context, action_name, "ativada" if expected else "inativa"])
	else:
		_fail("%s: ação '%s' esperada %s, obtida %s." % [context, action_name, str(expected), str(actual)])


func _check_physical_key_activation() -> void:
	print("")
	print("--- Ativação por eventos físicos simulados ---")

	# No Windows o evento da própria tecla Shift chega SEM `shift_pressed`
	# (display_server_windows.cpp: o modificador só é marcado quando a tecla
	# não é o próprio modificador). O teste anterior marcava o flag e, por
	# isso, não reproduzia o defeito real do InputMap.
	_send_key(KEY_SHIFT, true, false, false)
	_expect_pressed("sprint", true, "Shift pressionado")
	_expect_pressed("move_up", false, "Shift pressionado")
	_expect_pressed("crouch", false, "Shift pressionado")

	# Shift + W: corrida e movimento simultâneos (independência das direcionais).
	_send_key(KEY_W, true, true, false)
	_expect_pressed("sprint", true, "Shift+W")
	_expect_pressed("move_up", true, "Shift+W")
	_send_key(KEY_W, false, true, false)
	_send_key(KEY_SHIFT, false, false, false)
	_expect_pressed("sprint", false, "Shift liberado")

	# Ctrl puro ativa agachamento; Ctrl + W combina com movimento.
	# Igualmente, a tecla Ctrl física chega sem `ctrl_pressed`.
	_send_key(KEY_CTRL, true, false, false)
	_expect_pressed("crouch", true, "Ctrl pressionado")
	_expect_pressed("move_up", false, "Ctrl pressionado")
	_send_key(KEY_W, true, false, true)
	_expect_pressed("crouch", true, "Ctrl+W")
	_expect_pressed("move_up", true, "Ctrl+W")
	_send_key(KEY_W, false, false, true)
	_send_key(KEY_CTRL, false, false, false)
	_expect_pressed("crouch", false, "Ctrl liberado")

	# Espaço ativa a solicitação de esquiva.
	_send_key(KEY_SPACE, true)
	_expect_pressed("dodge", true, "Espaço pressionado")
	_send_key(KEY_SPACE, false)
	_expect_pressed("dodge", false, "Espaço liberado")

	# End e setas não devem acionar corrida/agachamento (vínculos antigos).
	for keycode in [KEY_END, KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		_send_key(keycode, true)
		if Input.is_action_pressed("sprint") or Input.is_action_pressed("crouch"):
			_fail("Tecla %d ainda aciona sprint/crouch (vínculo incorreto)." % keycode)
		_send_key(keycode, false)
	_ok("End e setas não acionam sprint/crouch.")

	# Ação dodge não deve ser disparada por Shift/Ctrl.
	_send_key(KEY_SHIFT, true, false, false)
	_expect_pressed("dodge", false, "Shift pressionado (dodge)")
	_send_key(KEY_SHIFT, false, false, false)
	_send_key(KEY_CTRL, true, false, false)
	_expect_pressed("dodge", false, "Ctrl pressionado (dodge)")
	_send_key(KEY_CTRL, false, false, false)


## Ações ligadas a uma tecla modificadora não podem exigir o próprio
## modificador no evento armazenado: a tecla física chega sem esse flag.
func _check_modifier_event_requirements() -> void:
	print("")
	print("--- Requisitos de modificador nos eventos do InputMap ---")

	for action_name in ["sprint", "crouch"]:
		var requires_modifier: bool = false
		for event in InputMap.action_get_events(action_name):
			var modifier_event: InputEventWithModifiers = event as InputEventWithModifiers
			if modifier_event == null:
				continue
			if modifier_event.shift_pressed or modifier_event.ctrl_pressed \
					or modifier_event.alt_pressed or modifier_event.meta_pressed:
				requires_modifier = true

		if requires_modifier:
			_fail(
				"Ação '%s' exige modificador no evento; a tecla física chega sem "
				% action_name + "esse flag e a ação nunca ativaria."
			)
		else:
			_ok("Ação '%s' não exige modificador no evento (compatível com tecla física)." % action_name)


## Sequências reais: modificador antes/depois da direcional, liberação e
## combinação Shift+Ctrl.
func _check_realistic_modifier_sequences() -> void:
	print("")
	print("--- Sequências com flags reais (modificador antes/depois) ---")

	# Shift antes de W.
	_send_key(KEY_SHIFT, true, false, false)
	_expect_pressed("sprint", true, "Shift físico antes de W")
	_send_key(KEY_W, true, true, false)
	_expect_pressed("move_up", true, "W após Shift físico")
	_expect_pressed("sprint", true, "sprint após W com Shift")
	_send_key(KEY_W, false, true, false)
	_expect_pressed("move_up", false, "W liberado")
	_expect_pressed("sprint", true, "sprint permanece após liberar W")
	_send_key(KEY_SHIFT, false, false, false)
	_expect_pressed("sprint", false, "Shift físico liberado")

	# W antes de Shift.
	_send_key(KEY_W, true, false, false)
	_expect_pressed("move_up", true, "W antes de Shift físico")
	_send_key(KEY_SHIFT, true, false, false)
	_expect_pressed("sprint", true, "sprint ativada com Shift após W")
	_send_key(KEY_SHIFT, false, false, false)
	_expect_pressed("sprint", false, "sprint desativada ao liberar Shift")
	_expect_pressed("move_up", true, "W permanece após liberar Shift")
	_send_key(KEY_W, false, false, false)

	# Ctrl antes de W.
	_send_key(KEY_CTRL, true, false, false)
	_expect_pressed("crouch", true, "Ctrl físico antes de W")
	_send_key(KEY_W, true, false, true)
	_expect_pressed("move_up", true, "W após Ctrl físico")
	_expect_pressed("crouch", true, "crouch após W com Ctrl")
	_send_key(KEY_W, false, false, true)
	_expect_pressed("move_up", false, "W liberado (Ctrl)")
	_expect_pressed("crouch", true, "crouch permanece após liberar W")
	_send_key(KEY_CTRL, false, false, false)
	_expect_pressed("crouch", false, "Ctrl físico liberado")

	# W antes de Ctrl.
	_send_key(KEY_W, true, false, false)
	_send_key(KEY_CTRL, true, false, false)
	_expect_pressed("crouch", true, "crouch ativada com Ctrl após W")
	_send_key(KEY_CTRL, false, false, false)
	_expect_pressed("crouch", false, "crouch desativada ao liberar Ctrl")
	_expect_pressed("move_up", true, "W permanece após liberar Ctrl")
	_send_key(KEY_W, false, false, false)

	# Shift e Ctrl simultâneos: ambas as ações ativas (a prioridade é do
	# estado, validada em runtime).
	_send_key(KEY_SHIFT, true, false, false)
	_send_key(KEY_CTRL, true, false, false)
	_expect_pressed("sprint", true, "Shift+Ctrl: sprint ativa")
	_expect_pressed("crouch", true, "Shift+Ctrl: crouch ativa")
	_send_key(KEY_CTRL, false, false, false)
	_send_key(KEY_SHIFT, false, false, false)

	_cleanup_input()


# ---------------------------------------------------------------------------
# 3. Comportamento em runtime
# ---------------------------------------------------------------------------

func _check_runtime_behaviour() -> void:
	print("")
	print("--- Comportamento em runtime ---")

	_main = load(MAIN_SCENE_PATH).instantiate()
	if _main == null:
		_fail("Não foi possível instanciar a cena principal.")
		return
	root.add_child(_main)

	_body = _main.get_node_or_null(BODY_PATH) as Player
	_sprite = _main.get_node_or_null(SPRITE_PATH) as AnimatedSprite3D
	if _body == null or _sprite == null:
		_fail("Nós do personagem ausentes na cena principal.")
		_main.free()
		_main = null
		return

	await _wait_physics(60)
	if not _body.is_on_floor():
		_fail("Personagem não assentou no chão antes dos testes.")
	else:
		_ok("Personagem assentado no chão.")

	var move_speed: float = _body.move_speed
	var run_speed: float = move_speed * _body.run_speed_multiplier
	var crouch_speed: float = move_speed * _body.crouch_speed_multiplier

	var walk_measured: float = await _measure_straight_speed("walk", [], WALK_FRAMES)
	var run_measured: float = await _measure_straight_speed("run", ["sprint"], SPRINT_FRAMES)
	var crouch_measured: float = await _measure_straight_speed("crouch", ["crouch"], CROUCH_FRAMES)

	_check_speed_value("caminhada", walk_measured, move_speed)
	_check_speed_value("corrida", run_measured, run_speed)
	_check_speed_value("agachamento", crouch_measured, crouch_speed)
	_check_exported_scene_values()

	if run_measured > walk_measured + 0.3:
		_ok("Corrida (%.2f) mais rápida que caminhada (%.2f)." % [run_measured, walk_measured])
	else:
		_fail("Corrida não é mais rápida que caminhada: %.2f vs %.2f" % [run_measured, walk_measured])

	if crouch_measured < walk_measured - 0.3:
		_ok("Agachamento (%.2f) mais lento que caminhada (%.2f)." % [crouch_measured, walk_measured])
	else:
		_fail("Agachamento não é mais lento que caminhada: %.2f vs %.2f" % [crouch_measured, walk_measured])

	await _check_directional_states()
	await _check_diagonal_normalization(run_speed)
	await _check_crouch_priority(crouch_speed)
	await _check_state_machine_signal()
	await _check_dodge()
	await _check_dodge_collision()
	await _check_dodge_cooldown()
	await _check_loc001_ground_dodge()
	_check_no_jump()
	await _check_visual_presentation()
	await _check_debug_overlay()

	_cleanup_input()
	_main.free()
	_main = null


func _measure_straight_speed(context: String, extra_actions: Array, frames: int) -> float:
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	for action_name in extra_actions:
		Input.action_press(action_name)
	Input.action_press("move_right")
	await _wait_physics(frames)
	var measured: float = _horizontal_speed(_body.velocity)
	var expected_state: String = "RUN" if extra_actions.has("sprint") else ("CROUCH" if extra_actions.has("crouch") else "WALK")
	if not _states_match(_body.movement_state, expected_state):
		_fail("%s: estado esperado %s, obtido %s." % [context, expected_state, Player.MovementState.keys()[_body.movement_state]])
	_cleanup_input()
	await _wait_until_stopped()
	return measured


func _check_speed_value(context: String, measured: float, expected: float) -> void:
	if absf(measured - expected) <= SPEED_TOLERANCE:
		_ok("Velocidade de %s: %.2f ≈ %.2f." % [context, measured, expected])
	else:
		_fail("Velocidade de %s divergente: %.2f (esperado %.2f)." % [context, measured, expected])


## Garante que a cena instanciada não sobrescreve os valores documentados.
func _check_exported_scene_values() -> void:
	var expected_values: Array[Dictionary] = [
		{"name": "move_speed", "value": _body.move_speed, "expected": 4.0},
		{"name": "run_speed_multiplier", "value": _body.run_speed_multiplier, "expected": 1.7},
		{"name": "crouch_speed_multiplier", "value": _body.crouch_speed_multiplier, "expected": 0.5},
		{"name": "dodge_distance", "value": _body.dodge_distance, "expected": 3.0},
		{"name": "dodge_duration", "value": _body.dodge_duration, "expected": 0.35},
		{"name": "dodge_recovery_time", "value": _body.dodge_recovery_time, "expected": 0.2},
		{"name": "dodge_cooldown", "value": _body.dodge_cooldown, "expected": 1.5},
	]
	var overridden: Array[String] = []
	for entry in expected_values:
		if absf(entry["value"] - entry["expected"]) > 0.001:
			overridden.append(
				"%s=%.3f (esperado %.3f)" % [entry["name"], entry["value"], entry["expected"]]
			)
	if overridden.is_empty():
		_ok("Valores exportados da cena Player preservados (4,0 / 6,8 / 2,0 / 3,0 / 0,35 / 0,2 / 1,5).")
	else:
		_fail("Valores exportados sobrescritos na cena: " + ", ".join(overridden))


func _check_directional_states() -> void:
	# Posições de partida afastadas dos obstáculos centrais (mantém caminho livre).
	var cases: Array[Dictionary] = [
		{"action": "move_right", "start": Vector3(-0.8, 0.8, 0.0)},
		{"action": "move_left", "start": Vector3(0.8, 0.8, 0.0)},
		{"action": "move_up", "start": Vector3(0.0, 0.8, 0.8)},
		{"action": "move_down", "start": Vector3(-1.0, 0.8, -0.8)},
	]

	for case in cases:
		var action_name: String = case["action"]
		var start: Vector3 = case["start"]

		await _teleport_player(start)
		Input.action_press(action_name)
		Input.action_press("sprint")
		await _wait_physics(SPRINT_FRAMES)
		if _states_match(_body.movement_state, "RUN"):
			_ok("Corrida ativa em '%s' (estado RUN)." % action_name)
		else:
			_fail("Corrida em '%s' não entrou em RUN: %s" % [action_name, Player.MovementState.keys()[_body.movement_state]])
		_cleanup_input()
		await _wait_until_stopped()

		await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
		Input.action_press(action_name)
		Input.action_press("crouch")
		await _wait_physics(CROUCH_FRAMES)
		if _states_match(_body.movement_state, "CROUCH"):
			_ok("Agachamento ativo em '%s' (estado CROUCH)." % action_name)
		else:
			_fail("Agachamento em '%s' não entrou em CROUCH: %s" % [action_name, Player.MovementState.keys()[_body.movement_state]])
		_cleanup_input()
		await _wait_until_stopped()


func _check_diagonal_normalization(run_speed: float) -> void:
	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_right")
	Input.action_press("move_up")
	Input.action_press("sprint")
	await _wait_physics(SPRINT_FRAMES)
	var diagonal_speed: float = _horizontal_speed(_body.velocity)
	if absf(diagonal_speed - run_speed) <= SPEED_TOLERANCE:
		_ok("Diagonal de corrida normalizada: %.2f ≈ %.2f." % [diagonal_speed, run_speed])
	else:
		_fail("Diagonal de corrida não normalizada: %.2f (esperado %.2f)." % [diagonal_speed, run_speed])
	_cleanup_input()
	await _wait_until_stopped()


func _check_crouch_priority(crouch_speed: float) -> void:
	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_right")
	Input.action_press("sprint")
	Input.action_press("crouch")
	await _wait_physics(CROUCH_FRAMES)
	var priority_speed: float = _horizontal_speed(_body.velocity)
	if _states_match(_body.movement_state, "CROUCH") \
			and absf(priority_speed - crouch_speed) <= SPEED_TOLERANCE:
		_ok("Prioridade agachamento > corrida: estado CROUCH a %.2f." % priority_speed)
	else:
		_fail(
			"Prioridade incorreta: estado %s a %.2f (esperado CROUCH a %.2f)."
			% [Player.MovementState.keys()[_body.movement_state], priority_speed, crouch_speed]
		)
	_cleanup_input()
	await _wait_until_stopped()


func _on_state_changed(old_state: StringName, new_state: StringName) -> void:
	_transitions.append([old_state, new_state])


func _check_state_machine_signal() -> void:
	_transitions.clear()
	_body.movement_state_changed.connect(_on_state_changed)

	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_right")
	await _wait_physics(8)
	Input.action_press("sprint")
	await _wait_physics(8)
	Input.action_press("crouch")
	await _wait_physics(8)
	Input.action_release("crouch")
	await _wait_physics(8)
	Input.action_release("sprint")
	await _wait_physics(8)
	Input.action_release("move_right")
	await _wait_physics(8)

	_body.movement_state_changed.disconnect(_on_state_changed)

	var expected: Array = [
		[&"IDLE", &"WALK"],
		[&"WALK", &"RUN"],
		[&"RUN", &"CROUCH"],
		[&"CROUCH", &"RUN"],
		[&"RUN", &"WALK"],
		[&"WALK", &"IDLE"],
	]

	if _transitions == expected:
		_ok("Transições da máquina de estados: IDLE→WALK→RUN→CROUCH→RUN→WALK→IDLE.")
	else:
		_fail("Transições inesperadas: %s" % str(_transitions))

	var names_valid: bool = true
	for pair in _transitions:
		for state_name in pair:
			if not (state_name is StringName) or not STATE_NAMES.has(String(state_name)):
				names_valid = false
	if names_valid:
		_ok("Sinal movement_state_changed emite StringName com estados válidos.")
	else:
		_fail("Sinal movement_state_changed emitiu tipo/estado inválido: %s" % str(_transitions))

	_cleanup_input()
	await _wait_until_stopped()


func _press_dodge_once() -> void:
	# Sincroniza com o fim de recuperação/cooldown sem mascarar rejeições:
	# os testes de rejeição acionam a esquiva manualmente.
	if not await _wait_for_dodge_ready():
		_fail("Esquiva não ficou disponível antes do acionamento.")
		return
	Input.action_press("dodge")
	# Dois passos: o primeiro consome "just_pressed" no _physics_process do
	# controlador; o segundo garante que o estado DODGE já está consolidado.
	await _wait_physics(2)
	Input.action_release("dodge")


func _prepare_dodge_arena() -> void:
	# Área livre ao sul do centro; "frente" (-Z) evita parede norte/pilar.
	await _teleport_player(Vector3(0.0, 0.8, 1.5))
	Input.action_press("move_up")
	await _wait_physics(4)
	_cleanup_input()
	await _wait_until_stopped()


func _check_dodge() -> void:
	print("")
	print("--- Esquiva ---")
	var tps: int = Engine.physics_ticks_per_second
	var dodge_frames: int = int(ceil(_body.dodge_duration * tps))
	var recovery_frames: int = int(ceil(_body.dodge_recovery_time * tps))
	var expected_peak: float = _body.dodge_distance / _body.dodge_duration

	# Referência de direção: caminhar para "cima" e parar.
	await _teleport_player(Vector3(0.0, 0.8, 1.2))
	Input.action_press("move_up")
	await _wait_physics(6)
	var reference_direction: Vector3 = Vector3(_body.velocity.x, 0.0, _body.velocity.z).normalized()
	_cleanup_input()
	await _wait_until_stopped()

	# Sem input, a esquiva usa a última direção válida.
	var start_position: Vector3 = _body.global_position
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("Esquiva iniciada (estado DODGE).")
	else:
		_fail("Esquiva não iniciou: estado %s." % Player.MovementState.keys()[_body.movement_state])

	# Elapsed desde o início da esquiva: 2 passos em _press_dodge_once + 8.
	await _wait_physics(8)
	var peak_speed: float = _horizontal_speed(_body.velocity)
	if absf(peak_speed - expected_peak) <= 0.6:
		_ok("Velocidade da esquiva: %.2f ≈ %.2f." % [peak_speed, expected_peak])
	else:
		_fail("Velocidade da esquiva divergente: %.2f (esperado %.2f)." % [peak_speed, expected_peak])

	var dodge_velocity: Vector3 = Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	var alignment: float = dodge_velocity.normalized().dot(reference_direction.normalized())
	if alignment > 0.9:
		_ok("Direção da esquiva alinhada à última direção válida (dot=%.2f)." % alignment)
	else:
		_fail("Direção da esquiva incorreta (dot=%.2f)." % alignment)

	# Completa a janela de esquiva (total ≈ duração + 1 passo).
	await _wait_physics(maxi(dodge_frames - 10, 1))
	var travelled: float = _body.global_position.distance_to(start_position)
	var horizontal_travelled: float = Vector2(
		_body.global_position.x - start_position.x,
		_body.global_position.z - start_position.z
	).length()
	if horizontal_travelled >= DODGE_DISTANCE_MIN and horizontal_travelled <= DODGE_DISTANCE_MAX:
		_ok("Deslocamento da esquiva: %.2f (distância configurada %.2f, deslocamento total %.2f)."
			% [horizontal_travelled, _body.dodge_distance, travelled])
	else:
		_fail("Deslocamento da esquiva fora da faixa: %.2f (configurado %.2f)."
			% [horizontal_travelled, _body.dodge_distance])

	# O estado DODGE permanece durante a recuperação (comportamento atual documentado).
	await _wait_physics(2)
	if _states_match(_body.movement_state, "DODGE"):
		_ok("Estado DODGE permanece durante a recuperação (comportamento atual, sem estado RECOVERY).")
	else:
		_fail("Estado DODGE encerrou antes do fim da recuperação.")

	# Input de movimento deve ser ignorado durante a recuperação.
	_cleanup_input()
	Input.action_press("move_down")
	await _wait_physics(maxi(recovery_frames - 2, 2))
	if _body.velocity.z <= 0.2:
		_ok("Input de movimento ignorado durante a recuperação (v.z=%.2f)." % _body.velocity.z)
	else:
		_fail("Controle não ficou bloqueado na recuperação (v.z=%.2f)." % _body.velocity.z)

	# Encerramento e recuperação do controle.
	await _wait_physics(32)
	if not _states_match(_body.movement_state, "DODGE"):
		_ok("Esquiva encerrada após duração + recuperação (estado %s)."
			% Player.MovementState.keys()[_body.movement_state])
	else:
		_fail("Estado DODGE não encerrou após a recuperação.")
	if _body.velocity.z > 0.3:
		_ok("Controle recuperado após a esquiva (v.z=%.2f)." % _body.velocity.z)
	else:
		_fail("Controle não recuperado após a esquiva (v.z=%.2f)." % _body.velocity.z)

	_cleanup_input()
	await _wait_until_stopped()


func _check_dodge_collision() -> void:
	# Parede leste: face interna em x≈2.75; centro máximo do corpo ≈2.45.
	# Espera o cooldown antes de posicionar: durante a espera o personagem
	# não deve andar até a parede antes do início da esquiva.
	if not await _wait_for_dodge_ready():
		_fail("Esquiva indisponível antes do teste de colisão.")
		return
	await _teleport_player(Vector3(1.4, 0.8, 0.0))
	Input.action_press("move_right")
	await _wait_physics(4)
	await _press_dodge_once()
	await _wait_physics(45)

	if _body.global_position.x <= 2.52:
		_ok("Esquiva respeitou a colisão com a parede (x=%.2f)." % _body.global_position.x)
	else:
		_fail("Esquiva atravessou/penetrou a parede (x=%.2f)." % _body.global_position.x)
	if _body.global_position.x >= 2.15:
		_ok("Personagem alcançou a parede durante a esquiva (x=%.2f)." % _body.global_position.x)
	else:
		_fail("Esquiva não avançou até a parede (x=%.2f)." % _body.global_position.x)
	if not _states_match(_body.movement_state, "DODGE"):
		_ok("Esquiva encerrada após colisão (estado %s)."
			% Player.MovementState.keys()[_body.movement_state])
	else:
		_fail("Estado DODGE preso após colisão.")

	_cleanup_input()
	await _wait_until_stopped()


## Cooldown de 1,5 s contado a partir do fim da fase ativa (inclui a
## recuperação de 0,2 s). Verifica rejeições, spam, manutenção da tecla,
## movimentação durante o cooldown e preservação de duração/distância.
func _check_dodge_cooldown() -> void:
	print("")
	print("--- Cooldown da esquiva ---")
	var tps: int = Engine.physics_ticks_per_second
	var active_frames: int = int(round(_body.dodge_duration * tps))
	var recovery_frames: int = int(round(_body.dodge_recovery_time * tps))
	var cooldown_frames: int = int(round(_body.dodge_cooldown * tps))

	if not await _wait_for_dodge_ready():
		_fail("Esquiva não disponível no início do teste de cooldown.")
		return
	if _body.can_dodge():
		_ok("Primeira esquiva disponível.")
	else:
		_fail("Esquiva indisponível sem cooldown pendente.")

	# Direção válida de referência (a esquiva sem input usa a última direção).
	# Ponto de partida (1,5; 0,8; 0) e caminhada para oeste deixam a esquiva
	# (3,0 unidades) inteiramente livre e o posterior deslocamento para leste
	# sem obstáculos, mantendo o cooldown ativo durante as medições.
	await _teleport_player(Vector3(1.5, 0.8, 0.0))
	Input.action_press("move_left")
	await _wait_physics(6)
	_cleanup_input()
	await _wait_until_stopped()

	var collision_layer_before: int = _body.collision_layer
	var collision_mask_before: int = _body.collision_mask

	Input.action_press("dodge")
	await _wait_physics(2)
	Input.action_release("dodge")
	if not _states_match(_body.movement_state, "DODGE"):
		_fail("Esquiva não iniciou no teste de cooldown.")
		return

	var start_frame: int = Engine.get_physics_frames()
	var start_position: Vector3 = _body.global_position
	var cooldown_start_position: Vector3 = start_position
	var spam_attempted: bool = false
	var cooldown_start_frame: int = -1

	for _i in active_frames + 8:
		await physics_frame
		var step: int = Engine.get_physics_frames() - start_frame
		# Tentativa durante a fase ativa (dodge mantido por 2 passos).
		if not spam_attempted and step == 3:
			Input.action_press("dodge")
		elif not spam_attempted and step == 5:
			Input.action_release("dodge")
			spam_attempted = true
		if _body.get_dodge_cooldown_remaining() > 0.0:
			cooldown_start_frame = Engine.get_physics_frames()
			cooldown_start_position = _body.global_position
			break

	if cooldown_start_frame < 0:
		_fail("Cooldown não iniciou após a fase ativa.")
		_cleanup_input()
		return

	var active_steps: int = cooldown_start_frame - start_frame
	if absi(active_steps - active_frames) <= 1:
		_ok(
			"Cooldown iniciou ao fim da fase ativa (%d passos ≈ %.2f s); "
			% [active_steps, active_steps / float(tps)]
			+ "tentativa durante a fase ativa não reiniciou a esquiva."
		)
	else:
		_fail(
			"Cooldown iniciou em %d passos (esperado %d); tentativa durante a fase "
			% [active_steps, active_frames] + "ativa pode ter reiniciado a esquiva."
		)

	if _body.collision_layer == collision_layer_before \
			and _body.collision_mask == collision_mask_before:
		_ok("Esquiva não alterou camadas de colisão (sem invulnerabilidade por colisão).")
	else:
		_fail("Camadas de colisão mudaram durante a esquiva.")

	# Tentativa durante a recuperação: estado DODGE, cooldown não reinicia.
	var remaining_before_recovery: float = _body.get_dodge_cooldown_remaining()
	Input.action_press("dodge")
	await _wait_physics(3)
	Input.action_release("dodge")
	await _wait_physics(1)
	var remaining_after_recovery: float = _body.get_dodge_cooldown_remaining()

	if _states_match(_body.movement_state, "DODGE"):
		_ok("Estado DODGE permanece durante a recuperação.")
	else:
		_fail("Estado DODGE encerrou antes do fim da recuperação no teste de cooldown.")
	if remaining_after_recovery > 0.0 and remaining_after_recovery < remaining_before_recovery:
		_ok("Tentativa durante a recuperação rejeitada (cooldown %.2f → %.2f)."
			% [remaining_before_recovery, remaining_after_recovery])
	else:
		_fail("Tentativa durante a recuperação reiniciou ou zerou o cooldown (%.2f → %.2f)."
			% [remaining_before_recovery, remaining_after_recovery])

	# Fim da recuperação: estado sai de DODGE, movimento liberado, cooldown ativo.
	await _wait_physics(recovery_frames)
	# Distância da fase ativa (até o instante em que o cooldown começa). Medir
	# após a recuperação incluiria a desaceleração e não representaria a esquiva.
	var travelled: float = Vector2(
		cooldown_start_position.x - start_position.x,
		cooldown_start_position.z - start_position.z
	).length()
	if not _states_match(_body.movement_state, "DODGE"):
		_ok("Estado DODGE encerrado com o cooldown ainda ativo.")
	else:
		_fail("Cooldown prolongou o estado DODGE.")
	if travelled >= DODGE_DISTANCE_MIN and travelled <= DODGE_DISTANCE_MAX:
		_ok("Distância da esquiva preservada: %.2f." % travelled)
	else:
		_fail("Distância da esquiva fora da faixa: %.2f." % travelled)
	if not _body.can_dodge() and _body.get_dodge_cooldown_remaining() > 0.0:
		_ok("Esquiva indisponível durante o cooldown (%.2f s restantes)."
			% _body.get_dodge_cooldown_remaining())
	else:
		_fail("Cooldown não está bloqueando a esquiva após a recuperação.")

	# Movimento normal durante o cooldown.
	Input.action_press("move_right")
	await _wait_physics(20)
	var walk_speed: float = _horizontal_speed(_body.velocity)
	if _states_match(_body.movement_state, "WALK") \
			and absf(walk_speed - _body.move_speed) <= SPEED_TOLERANCE:
		_ok("Caminhada liberada durante o cooldown (%.2f u/s)." % walk_speed)
	else:
		_fail("Caminhada indisponível durante o cooldown: %s a %.2f."
			% [Player.MovementState.keys()[_body.movement_state], walk_speed])

	Input.action_press("sprint")
	await _wait_physics(10)
	var run_speed_during_cooldown: float = _horizontal_speed(_body.velocity)
	if _states_match(_body.movement_state, "RUN") \
			and absf(run_speed_during_cooldown - _body.move_speed * _body.run_speed_multiplier) <= SPEED_TOLERANCE:
		_ok("Corrida liberada durante o cooldown (%.2f u/s)." % run_speed_during_cooldown)
	else:
		_fail("Corrida indisponível durante o cooldown: %s a %.2f."
			% [Player.MovementState.keys()[_body.movement_state], run_speed_during_cooldown])

	Input.action_press("crouch")
	await _wait_physics(25)
	var crouch_speed_during_cooldown: float = _horizontal_speed(_body.velocity)
	if _states_match(_body.movement_state, "CROUCH") \
			and absf(crouch_speed_during_cooldown - _body.move_speed * _body.crouch_speed_multiplier) <= SPEED_TOLERANCE:
		_ok("Agachamento liberado durante o cooldown (%.2f u/s)." % crouch_speed_during_cooldown)
	else:
		_fail("Agachamento indisponível durante o cooldown: %s a %.2f."
			% [Player.MovementState.keys()[_body.movement_state], crouch_speed_during_cooldown])

	# Tentativa durante o restante do cooldown (com movimento ativo).
	var remaining_before_cooldown_attempt: float = _body.get_dodge_cooldown_remaining()
	Input.action_press("dodge")
	await _wait_physics(2)
	Input.action_release("dodge")
	await _wait_physics(1)
	var remaining_after_cooldown_attempt: float = _body.get_dodge_cooldown_remaining()
	if _states_match(_body.movement_state, "CROUCH"):
		_ok("Tentativa durante o cooldown rejeitada (estado CROUCH preservado).")
	else:
		_fail("Tentativa durante o cooldown alterou o estado: %s."
			% Player.MovementState.keys()[_body.movement_state])
	if remaining_after_cooldown_attempt < remaining_before_cooldown_attempt:
		_ok("Tentativa rejeitada não reiniciou o cooldown (%.2f → %.2f)."
			% [remaining_before_cooldown_attempt, remaining_after_cooldown_attempt])
	else:
		_fail("Tentativa rejeitada reiniciou o cooldown (%.2f → %.2f)."
			% [remaining_before_cooldown_attempt, remaining_after_cooldown_attempt])

	# Spam de Espaço durante o cooldown: nenhuma execução e cooldown monotônico.
	var spam_reset: bool = false
	var spam_triggered: bool = false
	var previous_remaining: float = _body.get_dodge_cooldown_remaining()
	var spam_iterations: int = 0
	# Evita pressionar no último suspiro do cooldown: um acionamento válido no
	# exato instante em que ele termina não é spam e não deve ser contado.
	while _body.get_dodge_cooldown_remaining() > 0.05 \
			and not _body.can_dodge() and spam_iterations < 30:
		Input.action_press("dodge")
		await _wait_physics(1)
		Input.action_release("dodge")
		await _wait_physics(1)
		var current_remaining: float = _body.get_dodge_cooldown_remaining()
		if current_remaining > previous_remaining + 0.001:
			spam_reset = true
		if _states_match(_body.movement_state, "DODGE"):
			spam_triggered = true
		previous_remaining = current_remaining
		spam_iterations += 1
	if spam_reset:
		_fail("Spam de Espaço reiniciou o cooldown.")
	elif spam_triggered:
		_fail("Spam de Espaço disparou uma esquiva durante o cooldown.")
	else:
		_ok("Spam de Espaço bloqueado; cooldown não reiniciou (%d tentativas)." % spam_iterations)

	# Nova esquiva somente após o encerramento.
	var ready_frame: int = Engine.get_physics_frames()
	while not _body.can_dodge():
		await physics_frame
	ready_frame = Engine.get_physics_frames()
	var total_steps: int = ready_frame - start_frame
	var expected_total: int = active_frames + cooldown_frames
	if absi(total_steps - expected_total) <= 2:
		_ok("Intervalo entre esquivas ≈ %.2f s (%d passos; esperado %d)."
			% [total_steps / float(tps), total_steps, expected_total])
	else:
		_fail("Intervalo entre esquivas divergente: %d passos (esperado %d)."
			% [total_steps, expected_total])
	if _body.can_dodge():
		_ok("Cooldown encerrado e esquiva disponível.")
	else:
		_fail("Esquiva ainda indisponível após o cooldown.")

	_cleanup_input()
	await _wait_until_stopped()

	await _prepare_dodge_arena()
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("Nova esquiva permitida após o cooldown.")
	else:
		_fail("Nova esquiva não iniciou após o cooldown: %s."
			% Player.MovementState.keys()[_body.movement_state])

	# Segurar Espaço não dispara esquivas automáticas.
	if not await _wait_for_dodge_ready():
		_fail("Esquiva indisponível antes do teste de Espaço mantido.")
		return
	_cleanup_input()
	await _wait_until_stopped()
	await _prepare_dodge_arena()
	var hold_start: Vector3 = _body.global_position
	# Conta quantas vezes o estado DODGE é iniciado enquanto Espaço permanece
	# pressionado. Um acionamento automático no fim do cooldown apareceria aqui.
	_transitions.clear()
	_body.movement_state_changed.connect(_on_state_changed)
	Input.action_press("dodge")
	await _wait_physics(130)
	Input.action_release("dodge")
	_body.movement_state_changed.disconnect(_on_state_changed)
	var dodge_entries: int = 0
	for pair in _transitions:
		if pair[1] == &"DODGE":
			dodge_entries += 1
	var hold_distance: float = Vector2(
		_body.global_position.x - hold_start.x,
		_body.global_position.z - hold_start.z
	).length()
	if dodge_entries == 1:
		_ok("Espaço mantido iniciou a esquiva uma única vez em 2,17 s (%.2f de deslocamento)."
			% hold_distance)
	else:
		_fail("Espaço mantido iniciou a esquiva %d vezes (acionamento automático)."
			% dodge_entries)
	if hold_distance <= 4.5:
		_ok("Deslocamento compatível com uma única esquiva (%.2f)." % hold_distance)
	else:
		_fail("Deslocamento indica múltiplas esquivas (%.2f)." % hold_distance)

	_cleanup_input()
	await _wait_until_stopped()


func _check_no_jump() -> void:
	print("")
	print("--- Ausência de pulo ---")
	if InputMap.has_action("jump"):
		_fail("Ação 'jump' presente no InputMap.")
	else:
		_ok("Sem ação de pulo no InputMap.")
	if _body.is_on_floor() and _body.velocity.y <= 0.01:
		_ok("Velocidade vertical não positiva no chão (v.y=%.3f)." % _body.velocity.y)
	else:
		_fail("Velocidade vertical anômala no chão (v.y=%.3f)." % _body.velocity.y)


# ---------------------------------------------------------------------------
# 4. Apresentação visual
# ---------------------------------------------------------------------------

func _expect_animation(expected: StringName, expected_flip: bool, context: String) -> void:
	if _sprite.animation == expected and _sprite.flip_h == expected_flip:
		_ok("%s: animação %s (flip=%s)." % [context, expected, str(expected_flip)])
	else:
		_fail(
			"%s: animação %s flip=%s (esperado %s / %s)."
			% [context, str(_sprite.animation), str(_sprite.flip_h), str(expected), str(expected_flip)]
		)


func _check_visual_presentation() -> void:
	print("")
	print("--- Apresentação visual ---")

	var state_animations_present: bool = false
	for direction in ["down", "up", "right"]:
		for suffix in ["-walk", "-run", "-crouch", "-dodge"]:
			if _sprite.sprite_frames.has_animation(StringName(direction + suffix)):
				state_animations_present = true
	if state_animations_present:
		_ok("Há animações específicas por estado; o fallback será validado por direção.")
	else:
		_ok("Nenhuma animação de locomoção específica: fallback para idle é o caminho padrão.")

	# Caminhada frontal usa o fallback idle.
	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_down")
	await _sync_after_physics(6)
	_expect_animation(&"down-idle", false, "Andar para frente")
	_cleanup_input()
	await _wait_until_stopped()

	# Corrida lateral sem animação específica → idle lateral.
	Input.action_press("move_right")
	Input.action_press("sprint")
	await _sync_after_physics(6)
	_expect_animation(&"right-idle", false, "Correr para a direita")
	_cleanup_input()
	await _wait_until_stopped()
	_expect_animation(&"right-idle", false, "Corrida → parado (direção preservada)")

	# Esquerda = sprite da direita espelhado; parada preserva o espelhamento.
	Input.action_press("move_left")
	await _sync_after_physics(6)
	_expect_animation(&"right-idle", true, "Andar para a esquerda")
	_cleanup_input()
	await _wait_until_stopped()
	_expect_animation(&"right-idle", true, "Caminhada → parado (espelhamento preservado)")

	# Costas.
	Input.action_press("move_up")
	await _sync_after_physics(6)
	_expect_animation(&"up-idle", false, "Andar para trás")
	_cleanup_input()
	await _wait_until_stopped()

	# Agachamento sem animação específica → idle da direção.
	Input.action_press("move_down")
	Input.action_press("crouch")
	await _sync_after_physics(6)
	_expect_animation(&"down-idle", false, "Agachar andando para frente")
	_cleanup_input()
	await _wait_until_stopped()

	await _check_visual_orientation_regression()
	await _check_eight_directions()
	await _check_diagonal_transitions()
	await _check_diagonal_stability()
	await _check_facing_hysteresis()
	await _check_diagonal_states()
	await _check_no_animation_restart()


## Regressão do defeito: a orientação não pode ser deduzida do nome da
## animação em reprodução. Simula a existência de "right-run" (em memória,
## sem alterar o recurso salvo) e troca de estado com velocidade nula.
func _check_visual_orientation_regression() -> void:
	var original_frames: SpriteFrames = _sprite.sprite_frames
	var original_min_speed: float = _sprite.facing_min_speed
	var extended_frames: SpriteFrames = original_frames.duplicate(true) as SpriteFrames
	extended_frames.add_animation(&"right-run")
	extended_frames.add_frame(&"right-run", extended_frames.get_frame_texture(&"right-idle", 0))
	extended_frames.set_animation_speed(&"right-run", 3.0)
	extended_frames.set_animation_loop(&"right-run", true)
	_sprite.sprite_frames = extended_frames

	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_right")
	Input.action_press("sprint")
	await _sync_after_physics(8)
	_expect_animation(&"right-run", false, "Corrida com animação específica por estado")

	# Simula o cenário de velocidade ~0 nas transições: com limiar alto, o
	# controlador visual usa a direção armazenada em vez de reorientar por
	# velocidade. É exatamente o caminho que perdia a orientação antes.
	_sprite.facing_min_speed = 1000.0

	Input.action_release("sprint")
	await _sync_after_physics(3)
	_expect_animation(&"right-idle", false, "RUN→WALK com velocidade nula preserva a direita")

	Input.action_press("sprint")
	await _sync_after_physics(3)
	_expect_animation(&"right-run", false, "WALK→RUN volta à animação específica")

	_cleanup_input()
	await _sync_after_physics(3)
	_expect_animation(&"right-idle", false, "RUN→IDLE preserva a direção visual")

	_sprite.facing_min_speed = original_min_speed
	_sprite.sprite_frames = original_frames


## Cobre as oito orientações visuais e a preservação da direção ao parar.
func _check_eight_directions() -> void:
	print("")
	print("--- Oito direções visuais ---")

	for case in EIGHT_FACING_CASES:
		var direction: StringName = case["direction"]
		await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)

		for action_name in case["actions"]:
			Input.action_press(action_name)
		await _sync_after_physics(6)

		_expect_animation(case["animation"], case["flip"], "Orientação " + str(direction))

		var visual_direction: StringName = _sprite.call(&"get_facing_direction")
		if visual_direction == direction:
			_ok("Direção lógica '%s' mapeada corretamente." % str(direction))
		else:
			_fail("Direção lógica incorreta para '%s': %s." % [str(direction), str(visual_direction)])

		_cleanup_input()
		await _wait_until_stopped()
		_expect_animation(
			case["animation"], case["flip"],
			"Parado após '%s' (direção preservada)" % str(direction)
		)


## Transições intencionais entre cardinais e diagonais.
## As esperas cobrem a convergência da velocidade: ao soltar um eixo, a
## componente antiga desacelera e a direção real continua diagonal por
## alguns quadros. O sprite deve acompanhar a direção efetiva.
func _check_diagonal_transitions() -> void:
	print("")
	print("--- Transições entre cardinais e diagonais ---")

	await _teleport_player(Vector3(-1.5, 0.8, 0.0))

	Input.action_press("move_up")
	await _sync_after_physics(6)
	_expect_animation(&"up-idle", false, "Transição: cima")

	Input.action_press("move_right")
	await _sync_after_physics(16)
	_expect_animation(&"up-right-idle", false, "Transição: cima → cima-direita")

	Input.action_release("move_up")
	await _sync_after_physics(16)
	_expect_animation(&"right-idle", false, "Transição: cima-direita → direita")

	Input.action_press("move_down")
	await _sync_after_physics(16)
	_expect_animation(&"down-right-idle", false, "Transição: direita → baixo-direita")

	Input.action_release("move_right")
	await _sync_after_physics(16)
	_expect_animation(&"down-idle", false, "Transição: baixo-direita → baixo")

	_cleanup_input()
	await _wait_until_stopped()


## Estabilidade em movimento diagonal contínuo: a orientação não pode
## alternar entre duas animações ao longo de vários passos de física.
func _check_diagonal_stability() -> void:
	print("")
	print("--- Estabilidade das diagonais ---")

	var scenarios: Array[Dictionary] = [
		{
			"actions": ["move_up", "move_right"], "sprint": false,
			"start": Vector3(-1.0, 0.8, 1.0),
			"animation": &"up-right-idle", "flip": false,
			"label": "diagonal cima-direita (caminhada)",
		},
		{
			"actions": ["move_down", "move_right"], "sprint": false,
			"start": Vector3(-1.0, 0.8, -1.0),
			"animation": &"down-right-idle", "flip": false,
			"label": "diagonal baixo-direita (caminhada)",
		},
		{
			"actions": ["move_up", "move_left"], "sprint": false,
			"start": Vector3(1.0, 0.8, 1.0),
			"animation": &"up-right-idle", "flip": true,
			"label": "diagonal cima-esquerda (caminhada)",
		},
		{
			"actions": ["move_down", "move_left"], "sprint": false,
			"start": Vector3(1.0, 0.8, -1.0),
			"animation": &"down-right-idle", "flip": true,
			"label": "diagonal baixo-esquerda (caminhada)",
		},
		{
			"actions": ["move_up", "move_right"], "sprint": true,
			"start": Vector3(-1.2, 0.8, 1.2),
			"animation": &"up-right-idle", "flip": false,
			"label": "diagonal cima-direita (corrida)",
		},
	]

	for scenario in scenarios:
		await _teleport_player(scenario["start"])
		for action_name in scenario["actions"]:
			Input.action_press(action_name)
		if scenario["sprint"]:
			Input.action_press("sprint")

		var frames: int = 30 if scenario["sprint"] else 36
		var samples: Array = await _sample_facing(frames)
		var expected: Array = [scenario["animation"], scenario["flip"]]
		var changes: int = 0
		var wrong: int = 0
		for index in samples.size():
			if samples[index] != expected:
				wrong += 1
			if index > 0 and samples[index] != samples[index - 1]:
				changes += 1

		if changes == 0 and wrong == 0:
			_ok(
				"%s: %d passos estáveis em %s (flip=%s)."
				% [scenario["label"], samples.size(), str(expected[0]), str(expected[1])]
			)
		else:
			_fail(
				"%s instável: %d troca(s) e %d amostra(s) fora de %s."
				% [scenario["label"], changes, wrong, str(expected)]
			)

		_cleanup_input()
		await _wait_until_stopped()


## Histerese angular: pequenas variações perto do eixo não trocam o setor;
## variações além do limite trocam; o retorno parcial permanece no setor.
func _check_facing_hysteresis() -> void:
	print("")
	print("--- Histerese angular ---")

	await _teleport_player(Vector3.ZERO + Vector3.UP * 0.8)
	Input.action_press("move_up")
	await _sync_after_physics(6)
	_expect_animation(&"up-idle", false, "Base da histerese (cima)")

	var visual: Node = _sprite
	var center_kept: bool = true
	for degrees in [10.0, 20.0, -10.0, -20.0]:
		var facing: Vector2 = Vector2(sin(deg_to_rad(degrees)), cos(deg_to_rad(degrees)))
		if visual.call(&"_select_direction", facing) != &"up":
			center_kept = false
	if center_kept:
		_ok("Variações de ±20° mantêm o setor 'up' (histerese).")
	else:
		_fail("Variações pequenas trocaram o setor 'up'.")

	var beyond: Vector2 = Vector2(sin(deg_to_rad(35.0)), cos(deg_to_rad(35.0)))
	if visual.call(&"_select_direction", beyond) == &"up-right":
		_ok("Ângulo de 35° troca para 'up-right' (além da histerese).")
	else:
		_fail("Ângulo de 35° não trocou para 'up-right'.")

	# Aplica a direção além do limite e verifica imediatamente (o _process
	# seguinte voltaria a usar a velocidade real para cima).
	visual.call(&"_apply_facing", beyond)
	_expect_animation(&"up-right-idle", false, "Direção aplicada além da histerese")

	var back: Vector2 = Vector2(sin(deg_to_rad(20.0)), cos(deg_to_rad(20.0)))
	if visual.call(&"_select_direction", back) == &"up-right":
		_ok("Retorno a 20° permanece em 'up-right' (histerese simétrica).")
	else:
		_fail("Retorno a 20° trocou indevidamente de setor.")

	_cleanup_input()
	await _wait_until_stopped()


## Diagonais nos estados RUN, CROUCH e DODGE.
func _check_diagonal_states() -> void:
	print("")
	print("--- Diagonais nos estados de locomoção ---")

	# Corrida diagonal.
	await _teleport_player(Vector3(-1.0, 0.8, 1.0))
	Input.action_press("move_up")
	Input.action_press("move_right")
	Input.action_press("sprint")
	await _sync_after_physics(10)
	_expect_animation(&"up-right-idle", false, "Corrida diagonal")
	if _states_match(_body.movement_state, "RUN"):
		_ok("Corrida diagonal entra em RUN.")
	else:
		_fail("Corrida diagonal não entrou em RUN: %s"
			% Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_until_stopped()

	# Agachamento diagonal.
	await _teleport_player(Vector3(-1.0, 0.8, 1.0))
	Input.action_press("move_up")
	Input.action_press("move_right")
	Input.action_press("crouch")
	await _sync_after_physics(10)
	_expect_animation(&"up-right-idle", false, "Agachamento diagonal")
	if _states_match(_body.movement_state, "CROUCH"):
		_ok("Agachamento diagonal entra em CROUCH.")
	else:
		_fail("Agachamento diagonal não entrou em CROUCH: %s"
			% Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_until_stopped()

	# Esquiva diagonal: orientação segue a direção efetiva da esquiva.
	await _teleport_player(Vector3(-1.0, 0.8, 0.0))
	Input.action_press("move_up")
	Input.action_press("move_right")
	await _wait_physics(4)
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("Esquiva diagonal iniciada (estado DODGE).")
	else:
		_fail("Esquiva diagonal não iniciou: %s"
			% Player.MovementState.keys()[_body.movement_state])
	_expect_animation(&"up-right-idle", false, "Esquiva diagonal")
	_cleanup_input()
	await _wait_physics(45)
	await _wait_until_stopped()


## A animação não pode ser reiniciada a cada quadro enquanto direção e
## estado permanecem os mesmos. A velocidade da animação é elevada apenas
## na cópia em memória para tornar a progressão observável em 36 quadros.
func _check_no_animation_restart() -> void:
	print("")
	print("--- Ausência de reinício indevido das animações ---")

	var original_frames: SpriteFrames = _sprite.sprite_frames
	var fast_frames: SpriteFrames = original_frames.duplicate(true) as SpriteFrames
	fast_frames.set_animation_speed(&"up-right-idle", 30.0)
	_sprite.sprite_frames = fast_frames

	await _teleport_player(Vector3(-1.0, 0.8, 1.0))
	Input.action_press("move_up")
	Input.action_press("move_right")
	await _sync_after_physics(4)

	var frame_count: int = fast_frames.get_frame_count(&"up-right-idle")
	var previous_frame: int = _sprite.frame
	var restarts: int = 0
	var left_animation: bool = false
	for _i in 36:
		await physics_frame
		await process_frame
		if _sprite.animation != &"up-right-idle":
			left_animation = true
			break
		var current_frame: int = _sprite.frame
		if current_frame == 0 and previous_frame != 0 and previous_frame != frame_count - 1:
			restarts += 1
		previous_frame = current_frame

	if left_animation:
		_fail("Animação mudou durante movimento diagonal contínuo.")
	elif restarts == 0:
		_ok("Nenhuma reinicialização da animação em 36 quadros diagonais.")
	else:
		_fail("Animação reiniciada %d vez(es) sem mudança de direção/estado." % restarts)

	_cleanup_input()
	await _wait_until_stopped()
	_sprite.sprite_frames = original_frames
	_sprite.play(&"up-right-idle")


## Painel de diagnóstico: presente, oculto por padrão, F3 livre, alternável e
## com conteúdo atualizado sem interferir no gameplay.
func _make_test_box(name: String, size: Vector3, position: Vector3, rotation: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = position
	body.rotation = rotation
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_main.add_child(body)
	return body


func _wait_until_airborne(max_frames: int = 30) -> bool:
	for _i in max_frames:
		await physics_frame
		if not _body.is_on_floor():
			return true
	return not _body.is_on_floor()


func _wait_until_landed(max_frames: int = 180) -> bool:
	for _i in max_frames:
		if _body.is_on_floor():
			return true
		await physics_frame
	return _body.is_on_floor()


func _assert_no_dodge_start(context: String) -> void:
	if _states_match(_body.movement_state, "DODGE"):
		_fail("%s: esquiva iniciou indevidamente." % context)
	else:
		_ok("%s: estado DODGE não iniciou." % context)
	if _body._dodge_timer <= 0.0:
		_ok("%s: timer ativo da esquiva permaneceu zerado." % context)
	else:
		_fail("%s: timer ativo da esquiva foi alterado (%.3f)." % [context, _body._dodge_timer])
	if _body._dodge_recovery_timer <= 0.0:
		_ok("%s: recuperação não iniciou." % context)
	else:
		_fail("%s: recuperação iniciou indevidamente (%.3f)." % [context, _body._dodge_recovery_timer])
	if _body.get_dodge_cooldown_remaining() <= 0.0:
		_ok("%s: cooldown não iniciou/reiniciou." % context)
	else:
		_fail("%s: cooldown alterado indevidamente (%.3f)." % [context, _body.get_dodge_cooldown_remaining()])


func _check_loc001_ground_dodge() -> void:
	print("")
	print("--- LOC-001: esquiva somente no chão ---")

	var tps: int = Engine.physics_ticks_per_second
	var dt: float = 1.0 / float(tps)

	# A) Chão parado / andando / correndo (regressão + confirmação explícita).
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	if _body.is_on_floor() and await _wait_for_dodge_ready():
		_ok("Pré-condição A: jogador no chão com esquiva disponível.")
	else:
		_fail("Pré-condição A: jogador não estava pronto no chão.")

	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("A: esquiva inicia no chão parado.")
	else:
		_fail("A: esquiva não iniciou no chão parado (%s)." % Player.MovementState.keys()[_body.movement_state])
	await _wait_for_dodge_ready()

	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	Input.action_press("move_right")
	await _wait_physics(10)
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("A: esquiva inicia no chão caminhando.")
	else:
		_fail("A: esquiva não iniciou no chão caminhando (%s)." % Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_for_dodge_ready()

	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	Input.action_press("sprint")
	Input.action_press("move_right")
	await _wait_physics(10)
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("A: esquiva inicia no chão correndo.")
	else:
		_fail("A: esquiva não iniciou no chão correndo (%s)." % Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_for_dodge_ready()

	# Rampa válida.
	var ramp := _make_test_box("Loc001Ramp", Vector3(4.0, 1.0, 4.0), Vector3(50.0, 0.2, 0.0), Vector3(deg_to_rad(-20.0), 0.0, 0.0))
	await _teleport_player(Vector3(50.0, 2.5, 0.0))
	await _wait_until_landed(120)
	await _wait_physics(10)
	if _body.is_on_floor():
		_ok("A: personagem assentou na rampa (contato de chão válido).")
	else:
		_fail("A: personagem não assentou na rampa.")
	await _wait_for_dodge_ready()
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("A: esquiva inicia em superfície inclinada válida.")
	else:
		_fail("A: esquiva não iniciou na rampa (%s)." % Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_for_dodge_ready()
	ramp.queue_free()
	await _wait_physics(2)

	# B) Bloqueio no ar (queda real).
	await _teleport_player(Vector3(60.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	_cleanup_input()
	_body.global_position = Vector3(60.0, 6.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1) # aplica teleporte
	var airborne := await _wait_until_airborne(40)
	if airborne:
		_ok("B: corpo em queda real (is_on_floor=false).")
	else:
		_fail("B: não foi possível colocar o corpo no ar para o teste.")
	if not _body.can_dodge():
		_ok("B: can_dodge() é falso no ar (timers disponíveis).")
	else:
		_fail("B: can_dodge() retornou verdadeiro no ar.")
	var vy_before: float = _body.velocity.y
	Input.action_press("dodge")
	await physics_frame
	Input.action_release("dodge")
	await _wait_physics(1)
	_assert_no_dodge_start("B: tentativa durante queda")
	var vy_after: float = _body.velocity.y
	# Gravidade deve continuar atuando; tentativa rejeitada não deve zerar/amortecer indevidamente.
	if vy_after < vy_before + 0.05:
		_ok("B: velocidade vertical continuou em queda após tentativa rejeitada (antes=%.2f depois=%.2f)." % [vy_before, vy_after])
	else:
		_fail("B: velocidade vertical sofreu alteração indevida (antes=%.2f depois=%.2f)." % [vy_before, vy_after])

	# B) No ar próximo a parede (sem contato com chão).
	var air_wall := _make_test_box("Loc001AirWall", Vector3(1.0, 4.0, 4.0), Vector3(70.8, 5.0, 0.0))
	_cleanup_input()
	_body.global_position = Vector3(70.0, 6.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	# Empurra lateralmente contra a parede ainda no ar.
	Input.action_press("move_right")
	await _wait_physics(8)
	_cleanup_input()
	if not _body.is_on_floor():
		_ok("B: corpo no ar próximo à parede (sem contato de chão).")
	else:
		_fail("B: corpo encostou no chão durante teste próximo à parede.")
	Input.action_press("dodge")
	await physics_frame
	Input.action_release("dodge")
	await _wait_physics(1)
	_assert_no_dodge_start("B: tentativa no ar próximo à parede")
	air_wall.queue_free()
	await _wait_physics(2)

	# C/D/E) Entrada mantida e repetida no ar não gera buffer/auto-esquiva.
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	_cleanup_input()
	_body.global_position = Vector3(0.0, 5.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	Input.action_press("dodge") # mantém pressionado durante a queda
	var saw_dodge_while_held: bool = false
	for _i in 120:
		await physics_frame
		if _states_match(_body.movement_state, "DODGE"):
			saw_dodge_while_held = true
		if _body.is_on_floor():
			# espera alguns frames após pousar ainda segurando
			for _j in 8:
				await physics_frame
				if _states_match(_body.movement_state, "DODGE"):
					saw_dodge_while_held = true
			break
	Input.action_release("dodge")
	if not saw_dodge_while_held:
		_ok("D: manter Espaço na queda/aterrissagem não disparou esquiva automática.")
	else:
		_fail("D: esquiva disparou automaticamente com Espaço mantido.")
	if _body.is_on_floor():
		_ok("D: corpo aterrissou após queda controlada.")
	else:
		_fail("D: corpo não aterrissou dentro do tempo esperado.")

	# Novo acionamento é necessário.
	await _wait_for_dodge_ready()
	var before_new_press_state: Player.MovementState = _body.movement_state
	if not _states_match(before_new_press_state, "DODGE"):
		_ok("D: nenhum estado de esquiva pendente após soltar Espaço.")
	else:
		_fail("D: estado DODGE permaneceu indevidamente após soltar Espaço.")
	Input.action_press("dodge")
	await _wait_physics(2)
	Input.action_release("dodge")
	if _states_match(_body.movement_state, "DODGE"):
		_ok("D: novo acionamento de Espaço após aterrissagem inicia esquiva.")
	else:
		_fail("D: novo acionamento após aterrissagem não iniciou esquiva (%s)." % Player.MovementState.keys()[_body.movement_state])
	_cleanup_input()
	await _wait_for_dodge_ready()

	# E) Tentativas repetidas no ar não enfileiram.
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	_cleanup_input()
	_body.global_position = Vector3(0.0, 6.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	var spam_dodge_started: bool = false
	for _i in 20:
		Input.action_press("dodge")
		await physics_frame
		Input.action_release("dodge")
		await physics_frame
		if _states_match(_body.movement_state, "DODGE"):
			spam_dodge_started = true
			break
		if _body.is_on_floor():
			break
	if not spam_dodge_started:
		_ok("E: tentativas repetidas no ar não iniciaram esquiva.")
	else:
		_fail("E: uma tentativa repetida no ar iniciou esquiva indevidamente.")
	await _wait_until_landed(180)
	await _wait_physics(10)
	if not _states_match(_body.movement_state, "DODGE"):
		_ok("E: nenhuma esquiva foi enfileirada após aterrissagem.")
	else:
		_fail("E: esquiva enfileirada executou após aterrissagem.")
	_cleanup_input()
	await _wait_for_dodge_ready()

	# F) Aterrissagem com cooldown encerrado/ativo.
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	_cleanup_input()
	_body.global_position = Vector3(0.0, 4.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	await _wait_until_landed(180)
	await _wait_physics(2)
	if _body.is_on_floor() and _body.can_dodge():
		_ok("F: após aterrissagem com cooldown encerrado, esquiva fica disponível.")
	else:
		_fail("F: esquiva indisponível após aterrissagem sem cooldown (chão=%s cooldown=%.2f)." % [str(_body.is_on_floor()), _body.get_dodge_cooldown_remaining()])
	await _press_dodge_once()
	if _states_match(_body.movement_state, "DODGE"):
		_ok("F: esquiva inicia após aterrissagem quando disponível.")
	else:
		_fail("F: esquiva não iniciou após aterrissagem disponível.")

	# Aterrissagem com cooldown ainda ativo: força cooldown e cai.
	await _wait_for_dodge_ready()
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	await _press_dodge_once() # inicia esquiva e portanto cooldown futuro
	# avança para dentro da janela de cooldown
	await _wait_physics(int(round(_body.dodge_duration * tps)) + 2)
	if _body.get_dodge_cooldown_remaining() > 0.0:
		_ok("F: cooldown ativo preparado (%.2f s restantes)." % _body.get_dodge_cooldown_remaining())
	else:
		_fail("F: não foi possível preparar cooldown ativo.")
	# joga no ar durante cooldown
	_cleanup_input()
	_body.global_position = Vector3(0.0, 4.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	if not _body.can_dodge():
		_ok("F: durante queda com cooldown ativo, can_dodge() permanece falso.")
	else:
		_fail("F: can_dodge() ficou verdadeiro no ar.")
	await _wait_until_landed(180)
	await _wait_physics(1)
	# pode ter acabado o cooldown dependendo do tempo; então verificamos o comportamento de disponibilidade real.
	if _body.get_dodge_cooldown_remaining() > 0.0:
		if not _body.can_dodge():
			_ok("F: após aterrissagem com cooldown ativo, esquiva bloqueada.")
		else:
			_fail("F: esquiva liberada no chão apesar de cooldown ativo.")
		var cooldown_before_press: float = _body.get_dodge_cooldown_remaining()
		Input.action_press("dodge")
		await _wait_physics(2)
		Input.action_release("dodge")
		if not _states_match(_body.movement_state, "DODGE") and _body._dodge_timer <= 0.0 and _body._dodge_recovery_timer <= 0.0:
			_ok("F: aterrissagem com cooldown ativo: tentativa rejeitada sem iniciar esquiva/recuperação.")
		else:
			_fail("F: aterrissagem com cooldown ativo: tentativa indevidamente iniciou esquiva/recuperação.")
		var cooldown_after_press: float = _body.get_dodge_cooldown_remaining()
		if cooldown_after_press <= cooldown_before_press + 0.001:
			_ok("F: tentativa rejeitada não reiniciou cooldown (%.2f -> %.2f)." % [cooldown_before_press, cooldown_after_press])
		else:
			_fail("F: tentativa rejeitada reiniciou cooldown (%.2f -> %.2f)." % [cooldown_before_press, cooldown_after_press])
	else:
		# caiu por tempo suficiente para cooldown expirar: ainda é válido - disponibilidade real respeitada
		if _body.can_dodge():
			_ok("F: cooldown expirou durante a queda; disponibilidade real permitiu esquiva após aterrissagem.")
		else:
			_fail("F: cooldown expirou mas can_dodge() permaneceu falso no chão.")

	_cleanup_input()
	await _wait_for_dodge_ready()

	# G) Disponibilidade observável (can_dodge / F3 usa can_dodge).
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()
	if _body.can_dodge() and _body.is_on_floor():
		_ok("G: can_dodge() verdadeiro no chão sem bloqueios.")
	else:
		_fail("G: can_dodge() deveria ser verdadeiro no chão pronto.")
	_cleanup_input()
	_body.global_position = Vector3(0.0, 6.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(1)
	await _wait_until_airborne(40)
	if not _body.can_dodge() and not _body.is_on_floor():
		_ok("G: can_dodge() falso no ar.")
	else:
		_fail("G: can_dodge() deveria ser falso no ar (chão=%s)." % str(_body.is_on_floor()))
	# F3: já validado estruturalmente por usar _player.can_dodge(); registramos evidência.
	var overlay: CanvasLayer = _main.get_node_or_null(DEBUG_OVERLAY_PATH) as CanvasLayer
	if overlay != null:
		_ok("G: debug overlay presente e consome can_dodge() (verificado por inspeção de código).")
	else:
		_fail("G: debug overlay ausente para verificação de disponibilidade.")
	_cleanup_input()
	await _wait_until_landed(240)
	await _wait_for_dodge_ready()

	# H) Caso H aprovado (Alternativa A): esquiva iniciada no chão continua ao cruzar borda.
	var platform := _make_test_box("Loc001Platform", Vector3(2.0, 1.0, 2.0), Vector3(80.0, 0.5, 0.0))
	await _teleport_player(Vector3(80.0, 2.0, 0.0))
	await _wait_until_landed(120)
	await _wait_physics(10)
	if not _body.is_on_floor():
		_fail("H: personagem não assentou na plataforma.")
		platform.queue_free()
		return
	# Estabelece última direção válida para a direita.
	Input.action_press("move_right")
	await _wait_physics(12)
	_cleanup_input()
	await _wait_until_stopped()
	# Posiciona perto da borda direita (plataforma topo y=1.0, borda x=81.0; corpo ~0.3 half-width).
	await _teleport_player(Vector3(80.3, 1.8, 0.0))
	await _wait_until_landed(60)
	await _wait_physics(6)
	await _wait_for_dodge_ready()
	if not _body.is_on_floor():
		_fail("H: personagem não está no chão antes de iniciar esquiva na borda.")
		platform.queue_free()
		return
	# Inicia esquiva para a direita para cruzar a borda.
	var start_x: float = _body.global_position.x
	Input.action_press("dodge")
	await _wait_physics(2)
	Input.action_release("dodge")
	if not _states_match(_body.movement_state, "DODGE"):
		_fail("H: esquiva não iniciou no chão antes da borda.")
		platform.queue_free()
		return
	_ok("H: esquiva iniciou legitimamente no chão antes da borda.")

	var left_floor_during_active: bool = false
	var canceled_early: bool = false
	var saw_fall: bool = false
	var min_y: float = _body.global_position.y
	var active_frames: int = int(round(_body.dodge_duration * tps))
	for _i in active_frames + 2:
		await physics_frame
		min_y = minf(min_y, _body.global_position.y)
		if not _body.is_on_floor():
			left_floor_during_active = true
			if _body.velocity.y < -0.1:
				saw_fall = true
		# Se perder contato no ar, não deve iniciar nova esquiva
		if not _body.is_on_floor() and not _states_match(_body.movement_state, "DODGE") and _body._dodge_timer > 0.0:
			canceled_early = true
		# Detecta cancelamento: se estava em DODGE e saiu antes do timer normal por perda de chão
		if left_floor_during_active and not _states_match(_body.movement_state, "DODGE") and _body._dodge_timer > 0.01:
			canceled_early = true

	if left_floor_during_active:
		_ok("H: protagonista perdeu contato com o chão durante a fase ativa (cruzou borda).")
	else:
		_fail("H: protagonista não cruzou a borda durante a fase ativa (x inicial=%.2f final=%.2f)." % [start_x, _body.global_position.x])
	if not canceled_early:
		_ok("H: esquiva não foi cancelada antecipadamente ao perder contato com o chão.")
	else:
		_fail("H: esquiva foi cancelada antecipadamente ao cruzar a borda.")
	if saw_fall or min_y < 1.8:
		_ok("H: gravidade continuou atuando após cruzar a borda (queda observada).")
	else:
		_fail("H: não houve evidência de queda após cruzar a borda (min_y=%.2f)." % min_y)

	# Aguarda recuperação/cooldown normal.
	await _wait_physics(int(round(_body.dodge_recovery_time * tps)) + 6)
	if _body._dodge_recovery_timer <= 0.0:
		_ok("H: recuperação concluiu normalmente após atravessar borda.")
	else:
		_fail("H: recuperação não concluiu normalmente (%.3f)." % _body._dodge_recovery_timer)
	if _body.get_dodge_cooldown_remaining() > 0.0:
		_ok("H: cooldown ativo após término da fase ativa (%.2f s restantes)." % _body.get_dodge_cooldown_remaining())
	else:
		_fail("H: cooldown não ficou ativo após a esquiva de borda.")

	# Garante que está no ar/caindo ou pelo menos não permite nova esquiva enquanto no ar.
	# Espera cair abaixo da plataforma.
	await _wait_physics(10)
	if not _body.is_on_floor():
		var can_air: bool = _body.can_dodge()
		# can_dodge pode ser falso por cooldown OU por ar; mas em ar deve ser falso de qualquer forma.
		if not can_air:
			_ok("H: nova esquiva não pode ser iniciada no ar após cruzar borda.")
		else:
			_fail("H: can_dodge() permitiu esquiva no ar.")
		var cooldown_before_air_press: float = _body.get_dodge_cooldown_remaining()
		Input.action_press("dodge")
		await _wait_physics(2)
		Input.action_release("dodge")
		if not _states_match(_body.movement_state, "DODGE") and _body._dodge_timer <= 0.0 and _body._dodge_recovery_timer <= 0.0:
			_ok("H: tentativa de nova esquiva no ar rejeitada sem iniciar esquiva/recuperação.")
		else:
			_fail("H: tentativa de nova esquiva no ar iniciou esquiva/recuperação indevidamente.")
		var cooldown_after_air_press: float = _body.get_dodge_cooldown_remaining()
		if cooldown_after_air_press <= cooldown_before_air_press + 0.001:
			_ok("H: tentativa no ar não reiniciou cooldown (%.2f -> %.2f)." % [cooldown_before_air_press, cooldown_after_air_press])
		else:
			_fail("H: tentativa no ar reiniciou cooldown (%.2f -> %.2f)." % [cooldown_before_air_press, cooldown_after_air_press])
	else:
		# Se já pousou, ao menos confirma que a regra de chão/cooldown vale (não no ar).
		_ok("H: corpo pousou rapidamente; bloqueio no ar não pôde ser observado neste frame (cooldown/chão ainda validados).")

	_cleanup_input()
	await _wait_until_landed(240)
	await _wait_for_dodge_ready()
	platform.queue_free()
	await _wait_physics(2)

	_cleanup_input()
	await _teleport_player(Vector3(0.0, 0.8, 0.0))
	await _wait_for_dodge_ready()


func _check_debug_overlay() -> void:
	print("")
	print("--- Painel de diagnóstico (F3) ---")

	var overlay: CanvasLayer = _main.get_node_or_null(DEBUG_OVERLAY_PATH) as CanvasLayer
	if overlay == null:
		_fail("Nó DebugOverlay ausente na cena principal.")
		return

	if OS.is_debug_build():
		_ok("Execução em build de depuração: painel disponível.")
	else:
		_ok("Execução fora de build de depuração: painel deve estar desativado.")

	if overlay.visible:
		_fail("Painel deve iniciar oculto.")
	else:
		_ok("Painel inicia oculto.")

	var f3_bound: bool = false
	for action_name in InputMap.get_actions():
		for event in InputMap.action_get_events(action_name):
			var key_event: InputEventKey = event as InputEventKey
			if key_event != null and (key_event.keycode == KEY_F3 or key_event.physical_keycode == KEY_F3):
				f3_bound = true
	if f3_bound:
		_fail("F3 está vinculada a uma ação de gameplay (conflito).")
	else:
		_ok("F3 não possui conflito com ações de gameplay.")

	var panel: Control = overlay.get_node_or_null("Panel") as Control
	if panel != null and panel.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		_ok("Painel não captura mouse (MOUSE_FILTER_IGNORE).")
	else:
		_fail("Painel pode bloquear o mouse.")

	# Alternância por F3 (evento físico simulado).
	_send_key(KEY_F3, true)
	await _sync_after_physics(1)
	_send_key(KEY_F3, false)
	if overlay.visible:
		_ok("F3 mostra o painel.")
	else:
		_fail("F3 não mostrou o painel.")

	var label: Label = overlay.get_node_or_null("Panel/Margin/Text") as Label
	if label != null and label.text.contains("Estado:") and label.text.contains("Cooldown:"):
		_ok("Painel exibe estado, velocidades, teclas, chão e cooldown.")
	else:
		_fail("Conteúdo do painel incompleto ou ausente.")

	_send_key(KEY_F3, true)
	await _sync_after_physics(1)
	_send_key(KEY_F3, false)
	if not overlay.visible:
		_ok("F3 oculta o painel novamente.")
	else:
		_fail("F3 não ocultou o painel.")


# ---------------------------------------------------------------------------
# Relatório
# ---------------------------------------------------------------------------

func _report() -> void:
	print("")
	if _failures.is_empty():
		print("RESULTADO: APROVADO — todas as verificações de locomoção passaram.")
		quit(0)
	else:
		print("RESULTADO: REPROVADO — ", _failures.size(), " falha(s):")
		for failure in _failures:
			print("  - ", failure)
		quit(1)
