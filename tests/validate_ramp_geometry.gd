extends SceneTree
## Validação direcionada da geometria das rampas (subtarefa 007.2.2-B).
##
## Executar com:
##   godot --headless --path . -s res://tests/validate_ramp_geometry.gd
##
## Fase 1 (isolada): constrói piso plano + cunha trimesh + plataforma,
## comprova colisão em runtime, posição/orientação da superfície, normal
## física e, com o protagonista real (Scenes/Player.tscn), executa subida e
## descida usando apenas entradas normais (Input.action_press) e a física do
## próprio controlador. Nenhum move_and_slide() é chamado pelo teste.
##
## Fase 2 (arena): repete as verificações na cena final
## res://Scenes/debug/locomotion_test_arena.tscn, nas duas rampas.
##
## Sai com código 0 quando todas as verificações passam e 1 caso contrário.

const RAMP_SCRIPT_PATH: String = "res://Scripts/debug/ramp_geometry.gd"
const PLAYER_SCENE_PATH: String = "res://Scenes/Player.tscn"
const ARENA_SCENE_PATH: String = "res://Scenes/debug/locomotion_test_arena.tscn"

const BODY_HALF_HEIGHT: float = 0.6
const MOVE_ACTION_UP: String = "move_up"
const MOVE_ACTION_DOWN: String = "move_down"

## Inclinação de 24,8 graus (6,5 m horizontais, 3 m de altura).
const MAIN_SLOPE_NORMAL := Vector3(0.0, 0.907960, 0.419058)
## Inclinação de 14,6 graus (5 m horizontais, 1,3 m de altura).
const SMALL_SLOPE_NORMAL := Vector3(0.0, 0.967822, 0.251634)

var _failures: Array[String] = []
var _isolated_only: bool = false
var _world: Node3D
var _player_root: Node3D
var _body: Player


func _init() -> void:
	_run()


func _run() -> void:
	_isolated_only = OS.get_cmdline_user_args().has("--isolated")
	await _run_isolated_phase()
	await _free_world()
	if not _isolated_only:
		await _run_arena_phase()
	_report()


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


func _ok(message: String) -> void:
	print("[OK]   ", message)


func _fail(message: String) -> void:
	_failures.append(message)
	print("[FAIL] ", message)


func _check(condition: bool, message: String) -> void:
	if condition:
		_ok(message)
	else:
		_fail(message)


func _vec_close(a: Vector3, b: Vector3, epsilon: float) -> bool:
	return absf(a.x - b.x) <= epsilon and absf(a.y - b.y) <= epsilon and absf(a.z - b.z) <= epsilon


func _wait_physics(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _free_world() -> void:
	Input.action_release(MOVE_ACTION_UP)
	Input.action_release(MOVE_ACTION_DOWN)
	if _world != null:
		_world.queue_free()
		_world = null
		_body = null
		_player_root = null
	await process_frame
	await process_frame


func _add_box_body(size: Vector3, position: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	body.position = position
	_world.add_child(body)
	return body


func _make_ramp(length: float, rise: float, width: float, position: Vector3) -> StaticBody3D:
	var ramp := load(RAMP_SCRIPT_PATH).new() as StaticBody3D
	ramp.set("base_length", length)
	ramp.set("rise", rise)
	ramp.set("width", width)
	ramp.position = position
	_world.add_child(ramp)
	return ramp


func _ray_hit(from: Vector3, to: Vector3) -> Dictionary:
	var space := _world.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	return space.intersect_ray(query)


# ---------------------------------------------------------------------------
# Fase 1 — rampa isolada
# ---------------------------------------------------------------------------


func _run_isolated_phase() -> void:
	print("")
	print("== Fase 1: rampa isolada (piso + cunha trimesh + plataforma) ==")

	_world = Node3D.new()
	_world.name = "IsolatedRampWorld"
	root.add_child(_world)

	# Piso plano: topo em y = 0.
	_add_box_body(Vector3(24.0, 1.0, 24.0), Vector3(0.0, -0.5, 0.0))
	# Plataforma no topo da rampa: topo em y = 3, encostada em z = -6,5.
	_add_box_body(Vector3(6.0, 1.0, 6.0), Vector3(0.0, 2.5, -9.5))
	# Cunha: borda inferior em z = 0, borda superior em z = -6,5 (y = 3).
	var ramp := _make_ramp(6.5, 3.0, 3.0, Vector3(-1.5, 0.0, 0.0))

	_player_root = load(PLAYER_SCENE_PATH).instantiate()
	_player_root.position = Vector3(0.0, 0.8, 3.0)
	_world.add_child(_player_root)
	_body = _player_root.get_node("CharacterBody3D") as Player
	_check(_body != null, "protagonista real instanciado")

	# A construção dos filhos da rampa (_ready) é concluída após o primeiro
	# quadro; aguarda a física antes de inspecionar malha/colisor.
	await _wait_physics(90)

	_check(ramp.get_node_or_null("Mesh") is MeshInstance3D, "cunha possui MeshInstance3D")
	var collision := ramp.get_node_or_null("Collision") as CollisionShape3D
	_check(
		collision != null and collision.shape is ConcavePolygonShape3D,
		"cunha possui CollisionShape3D com ConcavePolygonShape3D"
	)
	var shape := collision.shape as ConcavePolygonShape3D
	_check(
		shape.get_faces().size() == 24,
		"colisor trimesh tem 8 triângulos (24 vértices): %d" % shape.get_faces().size()
	)
	_check(
		ramp.collision_layer == 1 and ramp.collision_mask == 1, "camada/máscara de colisão = 1/1"
	)

	_check(_body.is_on_floor(), "protagonista assentado no piso plano")

	_check_isolated_surface()
	await _ascend()
	await _descend()


func _check_isolated_surface() -> void:
	# z = -3,25 => y = 1,5 na superfície inclinada.
	var hit := _ray_hit(Vector3(0.0, 6.0, -3.25), Vector3(0.0, -1.0, -3.25))
	_check(not hit.is_empty(), "raio vertical encontra a rampa em runtime")
	if not hit.is_empty():
		_check(
			absf(hit.position.y - 1.5) < 0.02,
			"superfície em z=-3,25 está em y=1,5 (obtido %.4f)" % hit.position.y
		)
		_check(
			_vec_close(hit.normal, MAIN_SLOPE_NORMAL, 0.01),
			"normal física da rampa aponta para cima (obtida %s)" % str(hit.normal)
		)

	# Sem face vertical acima do piso: amostras de altura seguem a reta.
	var z_lo := _ray_hit(Vector3(0.0, 6.0, -0.5), Vector3(0.0, -1.0, -0.5))
	var z_hi := _ray_hit(Vector3(0.0, 6.0, -6.0), Vector3(0.0, -1.0, -6.0))
	_check(
		not z_lo.is_empty() and absf(z_lo.position.y - 0.2308) < 0.02,
		"borda inferior coincide com o piso sem degrau (y=0,231 em z=-0,5)"
	)
	_check(
		not z_hi.is_empty() and absf(z_hi.position.y - 2.7692) < 0.02,
		"rampa atinge a altura de 2,769 em z=-6,0"
	)

	# Face única: de dentro da cunha para cima não há colisão.
	var inside := _ray_hit(Vector3(0.0, 1.0, -3.25), Vector3(0.0, 4.0, -3.25))
	_check(inside.is_empty(), "face inclinada é de face única voltada para cima")


# ---------------------------------------------------------------------------
# Travessia com o protagonista real (entradas normais, física real)
# ---------------------------------------------------------------------------


func _ascend() -> void:
	var start := _body.global_position
	print("-- subida: início z=%.2f y=%.2f" % [start.z, start.y])

	Input.action_press(MOVE_ACTION_UP)
	var samples: Array = []
	var max_y := start.y
	var slope_normal_seen := false
	var frames := 0
	while frames < 720:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		max_y = maxf(max_y, pos.y)
		var normal := _body.get_floor_normal()
		if _body.is_on_floor() and _vec_close(normal, MAIN_SLOPE_NORMAL, 0.05):
			slope_normal_seen = true
		samples.append({"z": pos.z, "y": pos.y, "floor": _body.is_on_floor()})
		if pos.z <= -9.2:
			break
	Input.action_release(MOVE_ACTION_UP)
	await _wait_physics(40)

	_check(frames < 720, "subida concluída em %d quadros de física" % frames)
	_check(slope_normal_seen, "controlador reporta piso na rampa com a normal inclinada")

	var max_dy := 0.0
	for i in range(1, samples.size()):
		max_dy = maxf(max_dy, absf(samples[i].y - samples[i - 1].y))
	print(
		"-- subida: altura máxima y=%.3f, maior salto vertical entre quadros=%.4f" % [max_y, max_dy]
	)
	_check(max_y >= 3.55, "personagem ganhou altura até o topo (y=%.3f)" % max_y)
	_check(max_dy < 0.08, "sem degrau na entrada (maior dy=%.4f)" % max_dy)

	var end_pos := _body.global_position
	_check(_body.is_on_floor(), "personagem está no chão após a subida")
	_check(
		absf(end_pos.y - (3.0 + BODY_HALF_HEIGHT)) < 0.06,
		"personagem estabilizado na plataforma (y=%.3f)" % end_pos.y
	)


func _descend() -> void:
	print("-- descida: início z=%.2f y=%.2f" % [_body.global_position.z, _body.global_position.y])

	Input.action_press(MOVE_ACTION_DOWN)
	var samples: Array = []
	var airborne := 0
	var frames := 0
	while frames < 720:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		var on_floor := _body.is_on_floor()
		if not on_floor:
			airborne += 1
		samples.append({"z": pos.z, "y": pos.y, "floor": on_floor})
		if pos.z >= 0.6:
			break
	Input.action_release(MOVE_ACTION_DOWN)
	await _wait_physics(40)

	_check(frames < 720, "descida concluída em %d quadros de física" % frames)
	var max_dy := 0.0
	for i in range(1, samples.size()):
		max_dy = maxf(max_dy, absf(samples[i].y - samples[i - 1].y))
	print("-- descida: quadros sem chão=%d, maior dy entre quadros=%.4f" % [airborne, max_dy])
	_check(airborne <= 2, "personagem permaneceu apoiado ao descer a rampa")
	_check(max_dy < 0.08, "descida sem queda livre (maior dy=%.4f)" % max_dy)

	var end_pos := _body.global_position
	_check(end_pos.z >= 0.6, "personagem retornou ao piso plano (z=%.3f)" % end_pos.z)
	_check(_body.is_on_floor(), "personagem está no chão após a descida")
	_check(
		absf(end_pos.y - (0.0 + BODY_HALF_HEIGHT)) < 0.06,
		"altura final de piso (y=%.3f)" % end_pos.y
	)


# ---------------------------------------------------------------------------
# Fase 2 — arena final
# ---------------------------------------------------------------------------


func _run_arena_phase() -> void:
	print("")
	print("== Fase 2: arena final (duas rampas) ==")

	var arena := (load(ARENA_SCENE_PATH) as PackedScene).instantiate()
	_world = arena as Node3D
	root.add_child(_world)
	await _wait_physics(30)

	var main_ramp := _world.get_node_or_null("Geometry/MainRamp") as StaticBody3D
	var small_ramp := _world.get_node_or_null("Geometry/SmallRamp") as StaticBody3D
	_check(
		main_ramp != null and main_ramp.get_node_or_null("Collision") != null,
		"arena: MainRamp tem colisão"
	)
	_check(
		small_ramp != null and small_ramp.get_node_or_null("Collision") != null,
		"arena: SmallRamp tem colisão"
	)

	_body = _world.get_node("Player/CharacterBody3D") as Player
	_player_root = _world.get_node("Player") as Node3D
	_check(_body != null, "arena: protagonista real presente")

	_check_arena_surface(Vector3(1.5, 6.0, -5.25), 1.5, MAIN_SLOPE_NORMAL, "MainRamp")
	_check_arena_surface(Vector3(6.0, 6.0, 3.0), 0.65, SMALL_SLOPE_NORMAL, "SmallRamp")

	await _arena_main_ramp_traversal()
	await _arena_small_ramp_traversal()


func _check_arena_surface(
	ray_from: Vector3, expected_y: float, expected_normal: Vector3, label: String
) -> void:
	var hit := _ray_hit(ray_from, Vector3(ray_from.x, -1.0, ray_from.z))
	_check(not hit.is_empty(), "arena: raio encontra %s" % label)
	if hit.is_empty():
		return
	_check(
		absf(hit.position.y - expected_y) < 0.02,
		"arena: %s com superfície em y=%.3f (obtido %.3f)" % [label, expected_y, hit.position.y]
	)
	_check(
		_vec_close(hit.normal, expected_normal, 0.01),
		"arena: normal de %s correta (obtida %s)" % [label, str(hit.normal)]
	)


func _teleport_body(target: Vector3) -> void:
	Input.action_release(MOVE_ACTION_UP)
	Input.action_release(MOVE_ACTION_DOWN)
	_body.global_position = target
	_body.velocity = Vector3.ZERO
	await _wait_physics(40)


func _arena_main_ramp_traversal() -> void:
	print("-- MainRamp: subida")
	await _teleport_body(Vector3(1.5, 0.8, 0.5))
	_check(_body.is_on_floor(), "MainRamp: protagonista no piso antes da rampa")

	Input.action_press(MOVE_ACTION_UP)
	var max_y := _body.global_position.y
	var max_dy := 0.0
	var previous_y := _body.global_position.y
	var slope_normal_seen := false
	var frames := 0
	while frames < 720:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		max_dy = maxf(max_dy, absf(pos.y - previous_y))
		previous_y = pos.y
		max_y = maxf(max_y, pos.y)
		if _body.is_on_floor() and _vec_close(_body.get_floor_normal(), MAIN_SLOPE_NORMAL, 0.05):
			slope_normal_seen = true
		if pos.z <= -9.2:
			break
	Input.action_release(MOVE_ACTION_UP)
	await _wait_physics(40)

	_check(frames < 720, "MainRamp: subida completa em %d quadros" % frames)
	_check(slope_normal_seen, "MainRamp: piso inclinado reconhecido")
	_check(max_y >= 3.55, "MainRamp: altura máxima y=%.3f" % max_y)
	_check(max_dy < 0.08, "MainRamp: sem degrau na entrada (dy=%.4f)" % max_dy)
	_check(
		_body.is_on_floor() and absf(_body.global_position.y - 3.6) < 0.06,
		"MainRamp: personagem no topo (y=%.3f)" % _body.global_position.y
	)

	print("-- MainRamp: descida")
	Input.action_press(MOVE_ACTION_DOWN)
	var airborne := 0
	frames = 0
	var descent_max_dy := 0.0
	previous_y = _body.global_position.y
	while frames < 720:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		descent_max_dy = maxf(descent_max_dy, absf(pos.y - previous_y))
		previous_y = pos.y
		if not _body.is_on_floor():
			airborne += 1
		if pos.z >= 0.6:
			break
	Input.action_release(MOVE_ACTION_DOWN)
	await _wait_physics(40)

	_check(frames < 720, "MainRamp: descida completa em %d quadros" % frames)
	_check(airborne <= 2, "MainRamp: permaneceu apoiado na descida")
	_check(descent_max_dy < 0.08, "MainRamp: descida sem queda livre (dy=%.4f)" % descent_max_dy)
	_check(
		_body.is_on_floor() and absf(_body.global_position.y - 0.6) < 0.06,
		"MainRamp: retornou ao piso (y=%.3f)" % _body.global_position.y
	)


func _arena_small_ramp_traversal() -> void:
	print("-- SmallRamp: subida até o topo")
	await _teleport_body(Vector3(6.0, 0.8, 8.0))
	_check(_body.is_on_floor(), "SmallRamp: protagonista no piso antes da rampa")

	Input.action_press(MOVE_ACTION_UP)
	var max_y := _body.global_position.y
	var slope_normal_seen := false
	var frames := 0
	while frames < 480:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		max_y = maxf(max_y, pos.y)
		if _body.is_on_floor() and _vec_close(_body.get_floor_normal(), SMALL_SLOPE_NORMAL, 0.05):
			slope_normal_seen = true
		if pos.z <= 0.45:
			break
	Input.action_release(MOVE_ACTION_UP)
	await _wait_physics(40)

	_check(frames < 480, "SmallRamp: subida completa em %d quadros" % frames)
	_check(slope_normal_seen, "SmallRamp: piso inclinado reconhecido")
	_check(max_y >= 1.85, "SmallRamp: altura máxima no topo y=%.3f" % max_y)

	print("-- SmallRamp: retorno ao piso (borda de queda livre)")
	await _wait_physics(90)
	_check(
		_body.is_on_floor() and absf(_body.global_position.y - 0.6) < 0.06,
		(
			"SmallRamp: retornou ao piso após a borda (y=%.3f z=%.3f)"
			% [_body.global_position.y, _body.global_position.z]
		)
	)

	print("-- SmallRamp: descida pela própria rampa")
	await _teleport_body(Vector3(6.0, 0.8, 8.0))
	Input.action_press(MOVE_ACTION_UP)
	frames = 0
	slope_normal_seen = false
	while frames < 480:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		if _body.is_on_floor() and _vec_close(_body.get_floor_normal(), SMALL_SLOPE_NORMAL, 0.05):
			slope_normal_seen = true
		if pos.z <= 1.7:
			break
	Input.action_release(MOVE_ACTION_UP)
	await _wait_physics(40)
	_check(
		slope_normal_seen and _body.is_on_floor(),
		"SmallRamp: personagem parado sobre a rampa (y=%.3f)" % _body.global_position.y
	)

	Input.action_press(MOVE_ACTION_DOWN)
	var airborne := 0
	frames = 0
	var previous_y := _body.global_position.y
	var descent_max_dy := 0.0
	while frames < 480:
		await physics_frame
		frames += 1
		var pos := _body.global_position
		descent_max_dy = maxf(descent_max_dy, absf(pos.y - previous_y))
		previous_y = pos.y
		if not _body.is_on_floor():
			airborne += 1
		if pos.z >= 6.0:
			break
	Input.action_release(MOVE_ACTION_DOWN)
	await _wait_physics(40)

	_check(frames < 480, "SmallRamp: descida pela rampa em %d quadros" % frames)
	_check(airborne <= 2, "SmallRamp: permaneceu apoiado ao descer a rampa")
	_check(descent_max_dy < 0.08, "SmallRamp: descida sem queda livre (dy=%.4f)" % descent_max_dy)
	_check(
		_body.is_on_floor() and absf(_body.global_position.y - 0.6) < 0.06,
		"SmallRamp: retornou ao piso pela rampa (y=%.3f)" % _body.global_position.y
	)


# ---------------------------------------------------------------------------
# Relatório
# ---------------------------------------------------------------------------


func _report() -> void:
	print("")
	if _failures.is_empty():
		var scope := "fase isolada" if _isolated_only else "fase isolada + arena"
		print("[PASS] Geometria das rampas validada (%s)." % scope)
		quit(0)
	else:
		print("[FAIL] %d verificação(ões) falharam:" % _failures.size())
		for failure in _failures:
			print("  - ", failure)
		quit(1)
