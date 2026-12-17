extends GutTest
## LOC-002: agachamento físico (altura/colisor/espaço/integração).
## Headless/automático; não cobre sensação visual, F3 visual real nem teclado físico.

const ARENA_SCENE := "res://Scenes/debug/locomotion_test_arena.tscn"
const PLAYER_SCENE := "res://Scenes/Player.tscn"
const BODY_PATH := "Player/CharacterBody3D"

# Gate em (-8, 0, 5) dentro do piso (piso cobre x -12..12). Vão livre 1.0m (barra y=1.0..1.5).
const GATE_X := -8.0
const GATE_Z := 5.0
const GATE_BEFORE := Vector3(-10.5, 2.0, 5.0)
const GATE_UNDER := Vector3(-8.0, 2.0, 5.0)
const FLAT_POS := Vector3(-2.0, 2.0, 0.0)

var _arena: Node3D
var _body: Player

func before_each() -> void:
	_release_all()
	_arena = load(ARENA_SCENE).instantiate() as Node3D
	add_child_autofree(_arena)
	_body = _arena.get_node_or_null(BODY_PATH) as Player
	assert_not_null(_body, "Player/CharacterBody3D com script Player deve existir")
	await _settle_floor()

func after_each() -> void:
	_release_all()

func _physics_frames(n: int) -> void:
	for _i in n:
		await wait_physics_frames(1)

func _release_all() -> void:
	for a in [&"move_left", &"move_right", &"move_up", &"move_down", &"sprint", &"crouch", &"dodge"]:
		Input.action_release(a)

func _wait_until_on_floor(max_frames: int = 120) -> bool:
	for _i in max_frames:
		await wait_physics_frames(1)
		if _body.is_on_floor():
			return true
	return _body.is_on_floor()

func _settle_floor() -> void:
	var ok := await _wait_until_on_floor(180)
	assert_true(ok, "personagem deve estar no chão após setup")

func _teleport(pos: Vector3) -> void:
	_body.global_position = pos
	_body.velocity = Vector3.ZERO
	await _physics_frames(2)
	var ok := await _wait_until_on_floor(180)
	assert_true(ok, "personagem deve aterrissar após teleporte para %s" % str(pos))

func _get_shape_height() -> float:
	var col := _body.get_node("CollisionShape3D") as CollisionShape3D
	var box := col.shape as BoxShape3D
	return box.size.y if box != null else -1.0

func _get_shape_bottom_global_y() -> float:
	var col := _body.get_node("CollisionShape3D") as CollisionShape3D
	var box := col.shape as BoxShape3D
	if box == null:
		return INF
	return col.global_position.y - (box.size.y / 2.0)

func _assert_crouched_state() -> void:
	assert_true(_body.is_physically_crouched(), "deve estar fisicamente agachado")
	assert_almost_eq(_get_shape_height(), 0.9, 0.01, "altura agachada = 0.9")

func _assert_standing_state() -> void:
	assert_false(_body.is_physically_crouched(), "deve estar em pé")
	assert_almost_eq(_get_shape_height(), 1.2, 0.01, "altura em pé = 1.2")

func test_a_height_reduces_and_feet_preserved() -> void:
	await _teleport(FLAT_POS)
	var bottom_before := _get_shape_bottom_global_y()
	assert_almost_eq(_get_shape_height(), 1.2, 0.01, "altura em pé inicial")
	assert_false(_body.is_physically_crouched(), "não inicia agachado")

	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _physics_frames(5)
	assert_true(_body.is_on_floor(), "ainda no chão ao agachar")
	_assert_crouched_state()
	assert_almost_eq(_get_shape_bottom_global_y(), bottom_before, 0.05, "pés preservados (bottom)")
	assert_almost_eq(_body.get_collider_height(), 0.9, 0.01, "API altura agachada")
	_release_all()
	await _physics_frames(10)
	assert_false(_body.is_physically_crouched(), "levanta ao soltar Ctrl com espaço (D)")
	assert_almost_eq(_get_shape_height(), 1.2, 0.01, "altura volta a 1.2")

func test_b_crouch_speed_and_state() -> void:
	await _teleport(FLAT_POS)
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _physics_frames(40)
	assert_true(_body.is_on_floor(), "no chão durante medição de velocidade agachada")
	var speed := Vector2(_body.velocity.x, _body.velocity.z).length()
	assert_almost_eq(speed, 2.0, 0.25, "velocidade agachada ~2.0")
	assert_eq(_body.movement_state, Player.MovementState.CROUCH, "estado lógico CROUCH em movimento agachado (H)")
	_release_all()

func test_c_pass_under_crouch_gate_and_block_standing() -> void:
	# Gate em x=-8, vao livre 1.0m (topo em y=1.0), chão em y=0.
	# Player em pé (1.2) não deve passar; agachado (0.9) deve passar.
	await _teleport(GATE_BEFORE)
	assert_true(_body.is_on_floor(), "no chão antes de tentar passar em pé")
	Input.action_press(&"move_right")
	await _physics_frames(90)
	_release_all()
	await _physics_frames(10)
	assert_lt(_body.global_position.x, GATE_X - 0.6, "em pé é bloqueado pelo CrouchGate")
	assert_almost_eq(_get_shape_height(), 1.2, 0.01, "permaneceu em pé na tentativa bloqueada")

	# Agachado passa
	await _teleport(GATE_BEFORE)
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _physics_frames(10)
	assert_true(_body.is_physically_crouched(), "agachou antes de atravessar o gate")
	await _physics_frames(130)
	_release_all()
	await _physics_frames(10)
	assert_gt(_body.global_position.x, GATE_X + 1.0, "agachado passa pelo CrouchGate")

func test_d_stay_crouched_under_obstacle_and_auto_stand() -> void:
	# C=stay, D=auto: soltar Ctrl sob teto baixo mantém agachado; ao sair levanta.
	await _teleport(GATE_BEFORE)
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _wait_until_on_floor(30)
	# anda até ficar sob a barra (gate x=-8), agachado
	var entered := false
	for _i in 180:
		await wait_physics_frames(1)
		if _body.global_position.x >= GATE_X - 0.15 and _body.global_position.x <= GATE_X + 0.15:
			entered = true
			break
	assert_true(entered, "deve alcançar a região sob o gate agachado")
	assert_true(_body.is_physically_crouched(), "agachado sob o gate")

	# solta Ctrl ainda sob o gate (sem espaço para levantar)
	Input.action_release(&"crouch")
	Input.action_release(&"move_right")
	await _physics_frames(8)
	assert_true(_body.is_physically_crouched(), "permanece agachado sob obstáculo sem Ctrl (C)")
	assert_true(_body.is_forced_crouched(), "flag forçado ativa (C/H)")
	assert_almost_eq(_get_shape_height(), 0.9, 0.01, "altura permanece 0.9 sob obstáculo")

	# Sai da área do obstáculo e deve levantar automaticamente (D)
	Input.action_press(&"move_right")
	await _physics_frames(60)
	_release_all()
	await _physics_frames(15)
	assert_gt(_body.global_position.x, GATE_X + 1.0, "saiu debaixo do gate")
	assert_false(_body.is_physically_crouched(), "levanta automaticamente ao recuperar espaço (D)")
	assert_false(_body.is_forced_crouched(), "forçado limpo após levantar")
	assert_almost_eq(_get_shape_height(), 1.2, 0.01, "altura volta a 1.2")

func test_e_dodge_while_crouched_keeps_posture() -> void:
	# E=allow, F=keep
	await _teleport(FLAT_POS)
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _physics_frames(10)
	assert_true(_body.is_physically_crouched(), "agachado antes da esquiva")
	Input.action_press(&"dodge")
	await _physics_frames(1)
	Input.action_release(&"dodge")
	await _physics_frames(2)
	assert_eq(_body.movement_state, Player.MovementState.DODGE, "esquiva iniciou estando agachado (E)")
	assert_true(_body.is_physically_crouched(), "permanece agachado durante esquiva (F)")
	assert_almost_eq(_get_shape_height(), 0.9, 0.01, "colisor agachado durante esquiva")
	# espera recuperação terminar
	await _physics_frames(60)
	assert_true(_body.is_physically_crouched(), "ainda agachado após recuperação enquanto Ctrl pressionado (F)")
	_release_all()

func test_f_crouch_on_ramp_keeps_floor_contact() -> void:
	# usa MainRamp da arena (rampa longa, sobe em -Z)
	await _teleport(Vector3(0, 2, 0))
	# vai até a rampa e sobe agachado
	Input.action_press(&"move_up")
	await _physics_frames(50)
	Input.action_press(&"crouch")
	await _physics_frames(60)
	assert_true(_body.is_physically_crouched(), "agachado na rampa")
	assert_true(_body.is_on_floor(), "mantém contato com chão na rampa agachado")
	assert_almost_eq(_get_shape_height(), 0.9, 0.01, "altura agachada na rampa")
	# desce
	Input.action_release(&"move_up")
	Input.action_press(&"move_down")
	await _physics_frames(90)
	assert_true(_body.is_on_floor(), "contato ao descer rampa agachado")
	_release_all()

func test_g_airborne_keeps_crouch_posture() -> void:
	# G=keep: mantém postura no ar e reavalia no chão
	await _teleport(FLAT_POS)
	assert_true(_body.is_on_floor(), "no chão antes de agachar (G setup)")
	Input.action_press(&"crouch")
	await _physics_frames(5)
	assert_true(_body.is_physically_crouched(), "agachado no chão antes de cair (G)")

	# lança para o ar mantendo postura (sem piso sob nova posição alta mas com chão abaixo para pouso)
	# teleporta para cima mantendo estado agachado físico; não deve permitir mudança de postura no ar
	_body.global_position = Vector3(-2.0, 6.0, 0.0)
	_body.velocity = Vector3.ZERO
	await _physics_frames(2)
	assert_false(_body.is_on_floor(), "em estado aéreo para validar G")
	Input.action_release(&"crouch")
	await _physics_frames(2)
	if not _body.is_on_floor():
		assert_true(_body.is_physically_crouched(), "mantém postura agachada no ar (G)")

	# aterrissa
	var landed := await _wait_until_on_floor(240)
	assert_true(landed, "aterrissou")
	await _physics_frames(5)
	assert_false(_body.is_physically_crouched(), "levanta após aterrissar com espaço e sem Ctrl (G/D)")
	_release_all()

func test_h_instances_independent() -> void:
	var p2 := load(PLAYER_SCENE).instantiate() as Node3D
	_arena.add_child(p2)
	var body2 := p2.get_node_or_null("CharacterBody3D") as Player
	assert_not_null(body2, "segunda instância deve ter CharacterBody3D com script Player")
	await _physics_frames(5)

	await _teleport(FLAT_POS)
	# Instância 2 no ar: input global é o mesmo, mas guarda G impede mudar postura no ar.
	body2.global_position = Vector3(2, 6, 0)
	body2.velocity = Vector3.ZERO
	await _physics_frames(2)
	assert_false(body2.is_on_floor(), "segunda instância deve estar no ar para isolar input global")
	assert_false(body2.is_physically_crouched(), "segunda instância inicia em pé")

	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	await _physics_frames(10)
	assert_true(_body.is_physically_crouched(), "instância 1 agachada")
	assert_false(body2.is_physically_crouched(), "instância 2 não agachada (estado independente)")
	assert_almost_eq(body2.get_collider_height(), 1.2, 0.01, "instância 2 mantém 1.2")
	_release_all()
	p2.queue_free()

func test_i_debug_overlay_exposes_crouch_fields() -> void:
	var overlay := _arena.get_node_or_null("DebugOverlay")
	assert_not_null(overlay, "DebugOverlay existe")
	if overlay == null:
		return
	overlay.visible = true
	overlay._panel_visible = true
	overlay._refresh()
	var label := overlay.get_node("Panel/Margin/Text") as Label
	assert_not_null(label, "label do overlay existe")
	if label == null:
		return
	assert_string_contains(label.text, "Altura colisor:", "F3 mostra altura")
	assert_string_contains(label.text, "Agachado físico:", "F3 mostra agachado físico")
	assert_string_contains(label.text, "forçado:", "F3 mostra forçado")

	# vai para debaixo do gate agachado e solta Ctrl (fica forçado)
	await _teleport(GATE_BEFORE)
	Input.action_press(&"crouch")
	Input.action_press(&"move_right")
	var entered := false
	for _i in 180:
		await wait_physics_frames(1)
		if _body.global_position.x >= GATE_X - 0.15 and _body.global_position.x <= GATE_X + 0.15:
			entered = true
			break
	assert_true(entered, "deve alcançar região sob o gate para validar overlay forçado")
	Input.action_release(&"crouch")
	Input.action_release(&"move_right")
	await _physics_frames(8)
	assert_true(_body.is_physically_crouched(), "agachado sob obstáculo (setup overlay)")
	assert_true(_body.is_forced_crouched(), "forçado sob obstáculo (setup overlay)")
	overlay._refresh()
	assert_string_contains(label.text, "Agachado físico: sim", "F3 reflete agachado")
	assert_string_contains(label.text, "forçado: sim", "F3 reflete forçado")
	_release_all()
