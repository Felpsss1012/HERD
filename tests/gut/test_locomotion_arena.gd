extends GutTest
## Validação comportamental da arena de locomoção (subtarefa 007.2.2-C).
##
## Executar com:
##   godot --headless --path . -s addons/gut/gut_cmdln.gd \
##     -gtest=res://tests/gut/test_locomotion_arena.gd -gexit
##
## Cobre, sobre a cena final res://Scenes/debug/locomotion_test_arena.tscn e
## com o protagonista real:
##   D) walk/run/crouch e início de esquiva em rampa válida;
##   E) parede e superfície acima do limite de inclinação não são chão;
##   F) saída natural pela borda livre, queda real, pouso e retorno à
##      plataforma pela rampa;
##   G) Caso H (Alternativa A): esquiva iniciada no chão continua ao cruzar
##      a borda, com gravidade, recuperação/cooldown e bloqueio no ar;
##   Estrutura da arena: malha x colisão, borda livre e dados do painel F3.
##
## Nenhum move_and_slide() é chamado pelo teste: o deslocamento vem apenas de
## Input.action_press/ação e da física do controlador. A validação visual do
## painel F3 continua manual; aqui só se verifica o texto e os dados lidos.
##
## Este arquivo não substitui os quatro validadores existentes.

const ARENA_SCENE_PATH: String = "res://Scenes/debug/locomotion_test_arena.tscn"
const RAMP_SCRIPT_PATH: String = "res://Scripts/debug/ramp_geometry.gd"
const BODY_PATH: String = "Player/CharacterBody3D"
const OVERLAY_PATH: String = "DebugOverlay"

const FLOOR_Y: float = 0.6
const PLATFORM_Y: float = 3.6
const EDGE_Z: float = -8.5
const EDGE_X: float = -1.5

const ACTION_MOVE_UP: String = "move_up"
const ACTION_MOVE_DOWN: String = "move_down"
const ACTION_MOVE_LEFT: String = "move_left"
const ACTION_MOVE_RIGHT: String = "move_right"
const ACTION_SPRINT: String = "sprint"
const ACTION_CROUCH: String = "crouch"
const ACTION_DODGE: String = "dodge"

const ALL_ACTIONS: Array[String] = [
	ACTION_MOVE_LEFT,
	ACTION_MOVE_RIGHT,
	ACTION_MOVE_UP,
	ACTION_MOVE_DOWN,
	ACTION_SPRINT,
	ACTION_CROUCH,
	ACTION_DODGE,
]

var _arena: Node3D
var _body: Player


func before_each() -> void:
	Input.use_accumulated_input = false
	_release_all()
	_arena = (load(ARENA_SCENE_PATH) as PackedScene).instantiate() as Node3D
	add_child(_arena)
	await _wait_physics(5)
	_body = _arena.get_node_or_null(BODY_PATH) as Player
	if _body == null:
		fail_test("protagonista real não encontrado na arena")
		return
	await _place(Vector3(0.0, 0.8, 4.0))


func after_each() -> void:
	_release_all()
	Input.use_accumulated_input = true
	_body = null
	if is_instance_valid(_arena):
		_arena.queue_free()
	_arena = null
	await _wait_physics(2)


# ---------------------------------------------------------------------------
# D) Estados de locomoção na rampa principal (lado leste da arena)
# ---------------------------------------------------------------------------


func test_d_locomotion_states_on_main_ramp() -> void:
	if _body == null:
		return

	# Caminhada: entra na rampa e ganha altura.
	await _place(Vector3(1.5, 0.8, -1.0))
	assert_true(_body.is_on_floor(), "D: protagonista no piso antes da rampa")
	Input.action_press(ACTION_MOVE_UP)
	var walk_start := _body.global_position
	await _wait_physics(45)
	var walk_pos := _body.global_position
	assert_eq(_body.movement_state, Player.MovementState.WALK, "D: estado WALK na rampa")
	assert_lt(walk_pos.z, walk_start.z - 1.5, "D: caminhada deslocou o corpo para dentro da rampa")
	assert_gt(walk_pos.y, FLOOR_Y + 0.15, "D: caminhada ganhou altura (y=%.3f)" % walk_pos.y)
	assert_true(_body.is_on_floor(), "D: caminhada manteve contato de chão")
	assert_lt(_body.get_floor_normal().y, 0.99, "D: controlador reconhece a inclinação como chão")
	print("D: walk dz=%.2f dy=%.2f" % [walk_start.z - walk_pos.z, walk_pos.y - walk_start.y])
	_release_all()
	await _wait_physics(30)

	# Corrida.
	await _place(Vector3(1.5, 0.8, -1.0))
	Input.action_press(ACTION_SPRINT)
	Input.action_press(ACTION_MOVE_UP)
	await _wait_physics(40)
	var run_pos := _body.global_position
	assert_eq(_body.movement_state, Player.MovementState.RUN, "D: estado RUN na rampa")
	assert_gt(
		_horizontal_speed(),
		6.0,
		"D: corrida atinge velocidade de corrida na rampa (%.2f)" % _horizontal_speed()
	)
	assert_lt(run_pos.z, -3.0, "D: corrida avançou sobre a rampa")
	assert_gt(run_pos.y, 1.0, "D: corrida ganhou altura (y=%.3f)" % run_pos.y)
	assert_true(_body.is_on_floor(), "D: corrida manteve contato com a rampa")
	print("D: run speed=%.2f dz=%.2f" % [_horizontal_speed(), -1.0 - run_pos.z])
	_release_all()
	await _wait_physics(40)

	# Agachamento.
	await _place(Vector3(1.5, 0.8, -1.5))
	Input.action_press(ACTION_CROUCH)
	Input.action_press(ACTION_MOVE_UP)
	await _wait_physics(45)
	var crouch_pos := _body.global_position
	assert_eq(_body.movement_state, Player.MovementState.CROUCH, "D: estado CROUCH na rampa")
	assert_between(_horizontal_speed(), 1.5, 2.2, "D: velocidade de agachamento na rampa")
	assert_lt(crouch_pos.z, -2.4, "D: agachamento avançou sobre a rampa")
	assert_gt(crouch_pos.y, 0.75, "D: agachamento ganhou altura (y=%.3f)" % crouch_pos.y)
	assert_true(_body.is_on_floor(), "D: agachamento manteve contato com a rampa")
	print("D: crouch speed=%.2f dz=%.2f" % [_horizontal_speed(), -1.5 - crouch_pos.z])
	_release_all()
	await _wait_physics(30)

	# Esquiva iniciada em superfície inclinada válida.
	await _place(Vector3(1.5, 0.8, -1.0))
	Input.action_press(ACTION_MOVE_UP)
	await _wait_physics(20)
	assert_true(_body.is_on_floor(), "D: corpo sobre a rampa antes da esquiva")
	assert_lt(_body.get_floor_normal().y, 0.99, "D: esquiva será iniciada em superfície inclinada")
	var dodge_start := _body.global_position
	Input.action_press(ACTION_DODGE)
	await _wait_physics(2)
	Input.action_release(ACTION_DODGE)
	assert_eq(
		_body.movement_state,
		Player.MovementState.DODGE,
		"D: esquiva iniciou legitimamente na rampa"
	)

	var active_elapsed: int = 0
	while _body._dodge_timer > 0.0 and active_elapsed < 60:
		await _wait_physics(1)
		active_elapsed += 1
	var dodge_end := _body.global_position
	assert_gt(dodge_start.z - dodge_end.z, 2.0, "D: esquiva deslocou o corpo rampa acima")
	assert_gt(dodge_end.y, dodge_start.y + 0.15, "D: esquiva percorreu a inclinação")
	assert_lt(_body._dodge_timer, 0.02, "D: fase ativa da esquiva terminou normalmente")
	assert_gt(_body._dodge_recovery_timer, 0.0, "D: recuperação iniciou após a esquiva na rampa")
	assert_gt(
		_body.get_dodge_cooldown_remaining(), 0.0, "D: cooldown iniciou após a esquiva na rampa"
	)

	var recovery_elapsed: int = 0
	while _body._dodge_recovery_timer > 0.0 and recovery_elapsed < 60:
		await _wait_physics(1)
		recovery_elapsed += 1
	assert_lt(_body._dodge_recovery_timer, 0.02, "D: recuperação concluiu normalmente na rampa")
	assert_true(_body.is_on_floor(), "D: corpo permaneceu sobre a rampa")
	print(
		(
			"D: dodge dz=%.2f dy=%.2f em %d quadros"
			% [dodge_start.z - dodge_end.z, dodge_end.y - dodge_start.y, active_elapsed]
		)
	)
	_release_all()
	await _wait_for_dodge_ready()


# ---------------------------------------------------------------------------
# E) Parede e superfície acima do limite não são chão caminhável
# ---------------------------------------------------------------------------


func test_e_non_walkable_surfaces() -> void:
	if _body == null:
		return

	# Parede vertical da arena (ObstacleWall) não é chão.
	await _place(Vector3(-5.0, 0.8, 5.6))
	Input.action_press(ACTION_MOVE_DOWN)
	await _wait_physics(45)
	var wall_pos := _body.global_position
	assert_true(_body.is_on_wall(), "E: parede vertical detectada como parede")
	assert_lt(absf(_body.get_wall_normal().y), 0.2, "E: normal da parede é horizontal")
	assert_gt(
		_body.get_floor_normal().y, 0.99, "E: normal de chão continua vertical junto à parede"
	)
	assert_lt(wall_pos.y, FLOOR_Y + 0.1, "E: parede não elevou o personagem (y=%.3f)" % wall_pos.y)
	assert_lt(wall_pos.z, 6.7, "E: personagem foi bloqueado pela parede")
	_release_all()
	await _wait_physics(30)

	# Cunha temporária de ~63,4 graus (> 45 graus): não pode virar chão.
	var steep := load(RAMP_SCRIPT_PATH).new() as StaticBody3D
	steep.set("base_length", 4.0)
	steep.set("rise", 8.0)
	steep.set("width", 3.0)
	steep.position = Vector3(-9.0, 0.0, 6.0)
	_arena.add_child(steep)
	await _wait_physics(5)

	var hit := _ray(Vector3(-9.0, 10.0, 4.0), Vector3(-9.0, 0.0, 4.0))
	assert_false(hit.is_empty(), "E: raio encontra a superfície íngreme")
	if not hit.is_empty():
		var slope_angle := rad_to_deg(acos(clampf(hit.normal.y, -1.0, 1.0)))
		assert_gt(slope_angle, 45.0, "E: superfície acima do limite (%.1f graus)" % slope_angle)

	await _place(Vector3(-9.0, 0.8, 7.5))
	Input.action_press(ACTION_MOVE_UP)
	var steep_floor_seen: bool = false
	var steep_wall_seen: bool = false
	var steep_max_y: float = _body.global_position.y
	for _i in 90:
		await _wait_physics(1)
		steep_max_y = maxf(steep_max_y, _body.global_position.y)
		if _body.is_on_floor() and _body.get_floor_normal().y < 0.9:
			steep_floor_seen = true
		if _body.is_on_wall() and _body.get_wall_normal().y < 0.9:
			steep_wall_seen = true
	assert_false(steep_floor_seen, "E: face acima do limite nunca foi reportada como chão")
	assert_true(steep_wall_seen, "E: face acima do limite foi tratada como parede")
	print("E: y máximo na face íngreme = %.2f" % steep_max_y)
	_release_all()
	steep.queue_free()
	await _wait_physics(4)


# ---------------------------------------------------------------------------
# F) Queda livre pela borda oeste da plataforma e retorno pela rampa
# ---------------------------------------------------------------------------


func test_f_free_fall_from_platform_and_return() -> void:
	if _body == null:
		return

	# Sobe pela rampa principal (rota válida).
	await _place(Vector3(1.5, 0.8, 0.0))
	Input.action_press(ACTION_MOVE_UP)
	var ascent_frames: int = 0
	while ascent_frames < 420 and _body.global_position.z > -9.4:
		await _wait_physics(1)
		ascent_frames += 1
	_release_all()
	assert_lt(ascent_frames, 420, "F: subiu à plataforma pela rampa")
	assert_true(_body.is_on_floor(), "F: contato de chão na plataforma")
	assert_almost_eq(_body.global_position.y, PLATFORM_Y, 0.1, "F: altura da plataforma")
	assert_lt(_body.global_position.z, -8.4, "F: corpo dentro da plataforma")
	await _wait_physics(30)

	# Desloca-se para a metade oeste (sem rampa sob a borda).
	Input.action_press(ACTION_MOVE_LEFT)
	var west_frames: int = 0
	while west_frames < 180 and _body.global_position.x > EDGE_X + 0.1:
		await _wait_physics(1)
		west_frames += 1
	_release_all()
	await _wait_physics(20)
	assert_lt(_body.global_position.x, -1.0, "F: corpo na metade oeste")
	assert_true(_body.is_on_floor(), "F: ainda apoiado na plataforma")

	# Caminha naturalmente para fora da borda sul.
	var edge_start_y: float = _body.global_position.y
	Input.action_press(ACTION_MOVE_DOWN)
	var crossed_frames: int = 0
	while crossed_frames < 60 and _body.is_on_floor():
		await _wait_physics(1)
		crossed_frames += 1
	assert_false(_body.is_on_floor(), "F: perdeu contato ao cruzar a borda")
	assert_gt(_body.global_position.z, EDGE_Z, "F: cruzou a borda sul livre")
	assert_lt(_body.global_position.x, 0.0, "F: queda ocorre fora da área da rampa")

	var fall_frames: int = 0
	var premature_floor: bool = false
	var fell_below_platform: bool = _body.global_position.y < edge_start_y - 0.5
	while fall_frames < 180 and not _body.is_on_floor():
		await _wait_physics(1)
		fall_frames += 1
		if _body.global_position.y < edge_start_y - 0.5:
			fell_below_platform = true
		if _body.is_on_floor() and _body.global_position.y > FLOOR_Y + 0.3:
			premature_floor = true
	_release_all()
	assert_true(fell_below_platform, "F: queda real abaixo da plataforma")
	assert_false(premature_floor, "F: sem contato prematuro com rampa/plataforma")
	assert_true(_body.is_on_floor(), "F: aterrissou no piso")
	assert_almost_eq(_body.global_position.y, FLOOR_Y, 0.1, "F: altura final no piso")
	assert_lt(_body.global_position.x, 0.0, "F: pouso na metade oeste, longe da rampa")

	var air_time: float = float(fall_frames) / float(Engine.physics_ticks_per_second)
	assert_between(air_time, 0.6, 1.2, "F: tempo efetivo no ar suficiente para teste manual")
	print("F: tempo efetivo no ar = %.3f s (%d quadros)" % [air_time, fall_frames])

	# Retorna à plataforma pela rota válida (contorna a rampa pelo sul).
	await _wait_physics(20)
	Input.action_press(ACTION_MOVE_DOWN)
	var route_frames: int = 0
	while route_frames < 300 and _body.global_position.z < -1.2:
		await _wait_physics(1)
		route_frames += 1
	_release_all()
	assert_gt(_body.global_position.z, -1.6, "F: alcançou a base da rampa pelo sul")

	Input.action_press(ACTION_MOVE_RIGHT)
	route_frames = 0
	while route_frames < 240 and _body.global_position.x < 1.2:
		await _wait_physics(1)
		route_frames += 1
	_release_all()
	assert_gt(_body.global_position.x, 1.0, "F: alinhado com a rampa principal")

	Input.action_press(ACTION_MOVE_UP)
	var return_frames: int = 0
	while return_frames < 420 and _body.global_position.y < 3.4:
		await _wait_physics(1)
		return_frames += 1
	_release_all()
	assert_lt(return_frames, 420, "F: retorno à plataforma concluído")
	assert_true(_body.is_on_floor(), "F: apoiado na plataforma após retorno")
	assert_gt(_body.global_position.y, 3.4, "F: altura da plataforma no retorno")
	print("F: retorno à plataforma em %d quadros" % return_frames)


# ---------------------------------------------------------------------------
# G) Caso H na arena: esquiva cruza a borda livre durante a fase ativa
# ---------------------------------------------------------------------------


func test_g_case_h_dodge_across_free_edge() -> void:
	if _body == null:
		return

	await _place(Vector3(EDGE_X, 3.8, -10.0))
	assert_true(_body.is_on_floor(), "G: início no chão da plataforma")
	assert_almost_eq(
		_body.global_position.y, PLATFORM_Y, 0.1, "G: altura da plataforma antes da esquiva"
	)
	await _wait_for_dodge_ready()
	assert_true(_body.can_dodge(), "G: esquiva disponível no chão")

	Input.action_press(ACTION_MOVE_DOWN)
	await _wait_physics(3)
	var start_z: float = _body.global_position.z
	Input.action_press(ACTION_DODGE)
	await _wait_physics(2)
	Input.action_release(ACTION_DODGE)
	assert_eq(
		_body.movement_state, Player.MovementState.DODGE, "G: esquiva iniciou legitimamente no chão"
	)

	var start_y: float = _body.global_position.y
	var left_floor_active: bool = false
	var canceled_early: bool = false
	var gravity_seen: bool = false
	var active_air_frames: int = 0
	var min_y: float = _body.global_position.y
	var active_frames: int = int(round(_body.dodge_duration * Engine.physics_ticks_per_second)) + 2
	for _i in active_frames:
		await _wait_physics(1)
		min_y = minf(min_y, _body.global_position.y)
		if not _body.is_on_floor():
			left_floor_active = true
			active_air_frames += 1
			if _body.velocity.y < -0.1:
				gravity_seen = true
		if _body._dodge_timer > 0.0 and _body.movement_state != Player.MovementState.DODGE:
			canceled_early = true

	assert_true(left_floor_active, "G: perdeu contato com o chão durante a fase ativa")
	assert_false(canceled_early, "G: esquiva ativa continuou após cruzar a borda")
	assert_true(gravity_seen, "G: gravidade continuou atuando durante a esquiva")
	assert_gt(_body.global_position.z, EDGE_Z, "G: cruzou a borda sul livre")
	assert_lt(_body.global_position.x, 0.0, "G: atravessou a borda livre, fora da rampa")
	assert_lt(
		min_y, start_y - 0.1, "G: altura diminuiu durante a queda (%.2f -> %.2f)" % [start_y, min_y]
	)

	var active_wait: int = 0
	while _body._dodge_timer > 0.0 and active_wait < 60:
		await _wait_physics(1)
		active_wait += 1
	assert_lt(_body._dodge_timer, 0.02, "G: fase ativa terminou normalmente após a borda")
	assert_gt(_body._dodge_recovery_timer, 0.0, "G: recuperação preservada após a borda")
	var cooldown_at_end: float = _body.get_dodge_cooldown_remaining()
	assert_between(cooldown_at_end, 1.2, 1.5, "G: cooldown preservado (%.2f s)" % cooldown_at_end)
	print(
		(
			"G: ar na fase ativa=%d quadros, y mín=%.2f, cooldown=%.2f s"
			% [active_air_frames, min_y, cooldown_at_end]
		)
	)

	var recovery_wait: int = 0
	while _body._dodge_recovery_timer > 0.0 and recovery_wait < 60:
		await _wait_physics(1)
		recovery_wait += 1
	assert_lt(_body._dodge_recovery_timer, 0.02, "G: recuperação concluiu normalmente")
	assert_false(
		_body.is_on_floor(), "G: ainda em queda após recuperação (para testar bloqueio no ar)"
	)

	# Durante a queda, nova esquiva continua bloqueada.
	if not _body.is_on_floor():
		assert_false(_body.can_dodge(), "G: esquiva indisponível no ar")
		var timer_before: float = _body._dodge_timer
		var recovery_before: float = _body._dodge_recovery_timer
		var cooldown_before: float = _body.get_dodge_cooldown_remaining()
		Input.action_press(ACTION_DODGE)
		await _wait_physics(2)
		Input.action_release(ACTION_DODGE)
		assert_ne(
			_body.movement_state,
			Player.MovementState.DODGE,
			"G: tentativa no ar não iniciou nova esquiva"
		)
		assert_almost_eq(
			_body._dodge_timer, timer_before, 0.001, "G: tentativa no ar não alterou o timer ativo"
		)
		assert_almost_eq(
			_body._dodge_recovery_timer,
			recovery_before,
			0.001,
			"G: tentativa no ar não reiniciou a recuperação"
		)
		assert_lte(
			_body.get_dodge_cooldown_remaining(),
			cooldown_before + 0.05,
			"G: tentativa no ar não reiniciou o cooldown"
		)

	var land_frames: int = 0
	while not _body.is_on_floor() and land_frames < 180:
		await _wait_physics(1)
		land_frames += 1
	_release_all()
	assert_true(_body.is_on_floor(), "G: aterrissou após o Caso H")
	assert_almost_eq(_body.global_position.y, FLOOR_Y, 0.1, "G: altura final no piso")
	print(
		(
			"G: pouso em %d quadros, cooldown restante=%.2f s"
			% [land_frames, _body.get_dodge_cooldown_remaining()]
		)
	)

	# Cooldown ainda ativo no piso: tentativa rejeitada; depois libera.
	if _body.get_dodge_cooldown_remaining() > 0.0:
		assert_false(_body.can_dodge(), "G: cooldown ainda bloqueia esquiva no piso")
		Input.action_press(ACTION_DODGE)
		await _wait_physics(2)
		Input.action_release(ACTION_DODGE)
		assert_ne(
			_body.movement_state,
			Player.MovementState.DODGE,
			"G: tentativa com cooldown ativo foi rejeitada"
		)

	var cooldown_wait: int = 0
	while not _body.can_dodge() and cooldown_wait < 180:
		await _wait_physics(1)
		cooldown_wait += 1
	assert_true(_body.can_dodge(), "G: cooldown expirou e liberou a esquiva")
	Input.action_press(ACTION_DODGE)
	await _wait_physics(2)
	Input.action_release(ACTION_DODGE)
	assert_eq(
		_body.movement_state, Player.MovementState.DODGE, "G: nova esquiva funciona após o cooldown"
	)
	_release_all()


# ---------------------------------------------------------------------------
# Estrutura da arena, borda livre e dados observáveis do painel F3
# ---------------------------------------------------------------------------


func test_arena_structure_free_edge_and_f3_data() -> void:
	if _body == null:
		return

	for ramp_path in ["Geometry/MainRamp", "Geometry/SmallRamp"]:
		var ramp := _arena.get_node_or_null(ramp_path) as StaticBody3D
		assert_not_null(ramp, "arena: %s presente" % ramp_path)
		if ramp == null:
			continue
		var mesh_node := ramp.get_node_or_null("Mesh") as MeshInstance3D
		var collision := ramp.get_node_or_null("Collision") as CollisionShape3D
		assert_not_null(mesh_node, "arena: %s tem malha" % ramp_path)
		assert_not_null(collision, "arena: %s tem colisão" % ramp_path)
		if mesh_node == null or collision == null:
			continue
		var shape := collision.shape as ConcavePolygonShape3D
		assert_not_null(shape, "arena: %s usa trimesh" % ramp_path)
		if shape == null:
			continue
		assert_eq(shape.get_faces().size(), 24, "arena: %s colisão com 8 triângulos" % ramp_path)
		assert_eq(
			mesh_node.mesh.get_surface_count(), 1, "arena: %s malha com uma superfície" % ramp_path
		)
		var arrays: Array = mesh_node.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		assert_eq(verts.size(), 24, "arena: %s malha com 24 vértices" % ramp_path)
		var mesh_aabb: AABB = mesh_node.mesh.get_aabb()
		var faces_aabb := _points_aabb(shape.get_faces())
		assert_true(
			mesh_aabb.position.distance_to(faces_aabb.position) < 0.01,
			"arena: %s malha e colisão alinhadas" % ramp_path
		)
		assert_true(
			mesh_aabb.size.distance_to(faces_aabb.size) < 0.01,
			"arena: %s malha e colisão com o mesmo tamanho" % ramp_path
		)

	# Borda sul: oeste é queda livre; leste tem a rampa.
	var platform_hit := _ray(Vector3(EDGE_X, 10.0, -9.5), Vector3(EDGE_X, -1.0, -9.5))
	assert_false(platform_hit.is_empty(), "arena: raio encontra a plataforma")
	if not platform_hit.is_empty():
		assert_almost_eq(platform_hit.position.y, 3.0, 0.05, "arena: topo da plataforma em y=3")
	var free_hit := _ray(Vector3(EDGE_X, 10.0, -8.0), Vector3(EDGE_X, -1.0, -8.0))
	assert_false(free_hit.is_empty(), "arena: raio encontra o piso sob a borda")
	if not free_hit.is_empty():
		assert_almost_eq(
			free_hit.position.y, 0.0, 0.05, "arena: metade oeste da borda é queda livre"
		)
	var ramp_hit := _ray(Vector3(1.5, 10.0, -8.0), Vector3(1.5, -1.0, -8.0))
	assert_false(ramp_hit.is_empty(), "arena: raio encontra a rampa leste")
	if not ramp_hit.is_empty():
		assert_gt(ramp_hit.position.y, 2.0, "arena: metade leste da borda tem rampa")

	# Painel F3: oculto por padrão e refletindo os dados da arena.
	var overlay := _arena.get_node_or_null(OVERLAY_PATH) as CanvasLayer
	assert_not_null(overlay, "arena: painel F3 presente")
	if overlay == null:
		return
	assert_false(overlay.visible, "arena: painel F3 inicia oculto")
	_send_key(KEY_F3, true)
	await _wait_physics(1)
	_send_key(KEY_F3, false)
	assert_true(overlay.visible, "arena: F3 mostra o painel")
	var label := overlay.get_node_or_null("Panel/Margin/Text") as Label
	assert_not_null(label, "arena: painel F3 tem texto")
	if label == null:
		return
	assert_true(label.text.contains("Estado:"), "arena: F3 mostra estado")
	assert_true(
		label.text.contains("Esquiva disponível:"), "arena: F3 mostra disponibilidade da esquiva"
	)
	assert_true(label.text.contains("No chão: sim"), "arena: F3 mostra contato de chão")

	# Em queda real, o painel deve refletir chão/esquiva indisponíveis.
	_body.global_position = Vector3(0.0, 5.0, 4.0)
	_body.velocity = Vector3.ZERO
	await _wait_physics(3)
	_send_key(KEY_F3, true)
	await _wait_physics(1)
	_send_key(KEY_F3, false)
	_send_key(KEY_F3, true)
	await _wait_physics(1)
	_send_key(KEY_F3, false)
	assert_true(label.text.contains("No chão: não"), "arena: F3 mostra queda (No chão: não)")
	assert_true(
		label.text.contains("Esquiva disponível: não"),
		"arena: F3 mostra esquiva indisponível no ar"
	)
	_send_key(KEY_F3, true)
	await _wait_physics(1)
	_send_key(KEY_F3, false)
	assert_false(overlay.visible, "arena: F3 oculta o painel novamente")
	await _wait_until_landed()


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


func _wait_physics(frames: int) -> void:
	for _i in frames:
		await get_tree().physics_frame


func _place(target: Vector3) -> void:
	_release_all()
	_body.global_position = target
	_body.velocity = Vector3.ZERO
	await _wait_physics(2)
	for _i in 90:
		if _body.is_on_floor():
			break
		await _wait_physics(1)
	await _wait_physics(4)


func _wait_until_landed(max_frames: int = 180) -> void:
	for _i in max_frames:
		if _body.is_on_floor():
			return
		await _wait_physics(1)


func _wait_for_dodge_ready(max_frames: int = 180) -> void:
	for _i in max_frames:
		if _body.can_dodge():
			return
		await _wait_physics(1)


func _horizontal_speed() -> float:
	return Vector2(_body.velocity.x, _body.velocity.z).length()


func _release_all() -> void:
	for action in ALL_ACTIONS:
		Input.action_release(action)


func _send_key(keycode: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode as Key
	event.physical_keycode = keycode as Key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space := _body.get_world_3d().direct_space_state
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))


func _points_aabb(points: PackedVector3Array) -> AABB:
	var box := AABB(points[0], Vector3.ZERO)
	for point in points:
		box = box.expand(point)
	return box
