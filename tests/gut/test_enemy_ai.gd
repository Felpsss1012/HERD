extends GutTest
## Testes GUT da IA do inimigo (010.1-010.6) e de seus colisores/camadas.
##
## Executar:
##   godot --headless --path . -s addons/gut/gut_cmdln.gd \
##     -gtest=res://tests/gut/test_enemy_ai.gd -gexit

const ARENA_SCENE_PATH: String = "res://Scenes/enemies/enemy_test_arena.tscn"
const ENEMY_PATH: String = "EnemyController"
const PLAYER_PATH: String = "Player/CharacterBody3D"
const PLAYER_GROUND_Y: float = 0.6

var _arena: Node3D
var _enemy: EnemyController
var _player: Player


func before_each() -> void:
	Input.use_accumulated_input = false
	_release_all()
	_arena = (load(ARENA_SCENE_PATH) as PackedScene).instantiate() as Node3D
	add_child(_arena)
	_enemy = _arena.get_node_or_null(ENEMY_PATH) as EnemyController
	_player = _arena.get_node_or_null(PLAYER_PATH) as Player
	if _enemy == null or _player == null:
		fail_test("inimigo ou player ausente na arena de teste")
		return

	# Mantém os dois longe/parados antes de cada teste começar.
	_player.global_position = Vector3(9.0, PLAYER_GROUND_Y, 9.0)
	_player.velocity = Vector3.ZERO
	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	await _wait_physics(5)


func after_each() -> void:
	_release_all()
	Input.use_accumulated_input = true
	_enemy = null
	_player = null
	if is_instance_valid(_arena):
		_arena.queue_free()
	_arena = null
	await _wait_physics(2)


func test_enemy_colliders_layers_and_detection_sensor() -> void:
	if _enemy == null or _player == null:
		return

	# Corpo físico: camada 3 (inimigos = bit 4), colide com ambiente/player/interagíveis.
	assert_eq(_enemy.collision_layer, 4, "inimigo está na camada 3 (inimigos)")
	assert_eq(_enemy.collision_mask, 1 | 2 | 8, "inimigo colide com ambiente, player e interagíveis")
	assert_almost_eq(_enemy.global_position.y, 0.0, 0.05, "origem nos pés apoiada no piso")
	assert_true(_enemy.is_on_floor(), "inimigo apoiado no chão da arena")

	var body_shape_node := _enemy.get_node_or_null("CollisionShape3D") as CollisionShape3D
	assert_not_null(body_shape_node, "CollisionShape3D do corpo presente")
	if body_shape_node != null:
		var capsule := body_shape_node.shape as CapsuleShape3D
		assert_not_null(capsule, "colisor do corpo é cápsula")
		if capsule != null:
			assert_almost_eq(capsule.radius, 0.4, 0.001, "raio da cápsula")
			assert_almost_eq(capsule.height, 1.8, 0.001, "altura da cápsula")
		assert_almost_eq(body_shape_node.position.y, 0.9, 0.001, "cápsula centrada a 0,9 m dos pés")

	# Sensor de proximidade: não ocupa a camada de mundo, detecta somente o player.
	var zone := _enemy.get_node_or_null("DetectionZone") as Area3D
	assert_not_null(zone, "DetectionZone presente")
	if zone != null:
		assert_eq(zone.collision_layer, 0, "DetectionZone não ocupa camada física")
		assert_eq(zone.collision_mask, 2, "DetectionZone detecta a camada 2 (player)")
		assert_true(zone.monitoring, "DetectionZone monitora corpos")
		assert_false(zone.monitorable, "DetectionZone não é alvo de sensores")
		var zone_shape_node := zone.get_node_or_null("CollisionShape3D") as CollisionShape3D
		assert_not_null(zone_shape_node, "colisor da DetectionZone presente")
		if zone_shape_node != null:
			var cylinder := zone_shape_node.shape as CylinderShape3D
			assert_not_null(cylinder, "DetectionZone usa cilindro")
			if cylinder != null:
				assert_almost_eq(cylinder.radius, 2.0, 0.001, "raio de proximidade 2 m")

	assert_null(_enemy.get_node_or_null("VisionRayCast"), "RayCast morto removido da cena")
	assert_eq(_player.collision_layer, 2, "player está na camada 2")

	var agent := _enemy.get_node_or_null("NavigationAgent3D") as NavigationAgent3D
	assert_not_null(agent, "NavigationAgent3D presente")
	if agent != null:
		assert_false(agent.avoidance_enabled, "avoidance desligada sem tratamento de velocity_computed")
		assert_eq(agent.navigation_layers, 1, "agente usa a camada de navegação 1")


func test_detection_zone_triggers_suspicion() -> void:
	if _enemy == null or _player == null:
		return

	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	# Atrás do inimigo: fora do cone de visão, dentro do raio de 2 m do sensor.
	await _place_player(Vector3(5.5, PLAYER_GROUND_Y, 5.2))
	await _wait_physics(3)

	assert_eq(_enemy.state, EnemyController.AIState.SUSPICION, "entrada na DetectionZone gera SUSPICION")
	assert_lt(
		_enemy.last_known_position.distance_to(_player.global_position),
		0.05,
		"posição da suspeita é a do player"
	)


func test_vision_cone_angle_distance_blocking_and_crouch() -> void:
	if _enemy == null or _player == null:
		return

	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	await _place_player(Vector3(5.0, PLAYER_GROUND_Y, 1.0))
	await _wait_physics(2)

	assert_true(_enemy._is_in_vision_cone(_player.global_position), "player à frente dentro do cone")
	assert_true(_enemy._can_see_player(), "linha de visão livre aceita o player")

	# Lateral a 90 graus: fora do meio-ângulo de 60 graus.
	_enemy.rotation.y = 0.0
	assert_false(
		_enemy._is_in_vision_cone(Vector3(9.0, 0.0, 4.0)), "lateral a 90 graus fica fora do cone"
	)
	assert_false(
		_enemy._is_in_vision_cone(Vector3(5.0, 0.0, -17.0)), "ponto a 21 m excede sight_distance"
	)

	# Parede/obstáculo entre inimigo e player bloqueia o raycast.
	_reset_enemy(Vector3(0.0, 0.0, 4.0), 0.0)
	await _place_player(Vector3(0.0, PLAYER_GROUND_Y, -3.0))
	await _wait_physics(2)
	assert_false(_enemy._can_see_player(), "VisionBlocker no meio bloqueia a linha de visão")

	await _place_player(Vector3(0.0, PLAYER_GROUND_Y, 2.5))
	await _wait_physics(2)
	assert_true(_enemy._can_see_player(), "mesmo raio livre volta a ver o player")

	# Agachamento físico reduz a visibilidade (crouch_penalty) na distância curta.
	var standing_ratio := _enemy.get_visibility_ratio(_player)
	Input.action_press(&"crouch")
	await _wait_physics(4)
	assert_true(_player.is_physically_crouched(), "player está fisicamente agachado")
	var crouched_ratio := _enemy.get_visibility_ratio(_player)
	assert_almost_eq(
		crouched_ratio, standing_ratio * _enemy.crouch_penalty, 0.02, "agachado reduz visibilidade"
	)
	_release_all()
	await _wait_physics(2)


func test_perception_accumulates_decays_and_emits_signal() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	var changes: Array[float] = []
	enemy.perception_changed.connect(
		func(ratio: float) -> void: changes.append(ratio)
	)

	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	await _place_player(Vector3(5.0, PLAYER_GROUND_Y, 1.0))
	await _wait_physics(20)

	var accumulated := enemy.get_perception_level()
	assert_gt(accumulated, 0.1, "percepção acumula com visão livre")
	assert_lt(
		accumulated,
		enemy.suspicion_threshold,
		"suspeita gradual: ainda abaixo de SUSPICION em 20 quadros"
	)
	assert_gt(changes.size(), 0, "sinal perception_changed emitido ao acumular")

	await _place_player(Vector3(9.0, PLAYER_GROUND_Y, 9.0))
	var before_decay := enemy.get_perception_level()
	await _wait_physics(20)
	var after_decay := enemy.get_perception_level()
	assert_lt(after_decay, before_decay - 0.02, "percepção decai sem linha de visão")


func test_detection_reaches_chase_and_lost_sight_searches() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	var spotted: Array[Node3D] = []
	var alerts: Array[StringName] = []
	enemy.enemy_spotted.connect(
		func(target: Node3D) -> void: spotted.append(target)
	)
	enemy.enemy_alert.connect(
		func(state_name: StringName) -> void: alerts.append(state_name)
	)

	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	await _place_player(Vector3(5.0, PLAYER_GROUND_Y, 2.0))

	var reached_chase := await _wait_until(
		func() -> bool: return enemy.state == EnemyController.AIState.CHASE, 130
	)
	assert_true(reached_chase, "detecção gradual leva a CHASE")
	assert_eq(spotted.size(), 1, "enemy_spotted emitido uma única vez na detecção")
	if not spotted.is_empty():
		assert_eq(spotted[0], _player as Node3D, "alvo do sinal é o player")
	assert_eq(enemy.spotted_player, _player as Node3D, "spotted_player registrado")
	assert_true(alerts.has(&"SUSPICION"), "passou por SUSPICION antes de CHASE")
	assert_true(alerts.has(&"CHASE"), "entrou em CHASE")

	# Perde a visão atrás do obstáculo no centro da arena.
	enemy.global_position = Vector3(0.0, 0.0, 4.0)
	enemy.velocity = Vector3.ZERO
	await _place_player(Vector3(0.0, PLAYER_GROUND_Y, -3.0))
	var started_searching := await _wait_until(
		func() -> bool: return enemy.state == EnemyController.AIState.SEARCHING, 30
	)
	assert_true(started_searching, "perder a visão em CHASE inicia SEARCHING")
	assert_true(alerts.has(&"SEARCHING"), "alerta SEARCHING emitido")
	assert_null(enemy.spotted_player, "spotted_player limpo ao perder a visão")


func test_trigger_methods_and_timeouts() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)

	enemy.trigger_suspicion(Vector3(5.0, 0.0, 5.0))
	assert_eq(enemy.state, EnemyController.AIState.SUSPICION, "trigger_suspicion entra em SUSPICION")
	assert_almost_eq(enemy.last_known_position.z, 5.0, 0.001, "posição da suspeita registrada")
	enemy.suspicion_timer = 0.05
	await _wait_physics(6)
	assert_eq(enemy.state, EnemyController.AIState.PATROL, "timeout de SUSPICION volta a PATROL")

	enemy.max_investigate_time = 0.05
	enemy.investigate_position(Vector3(5.0, 0.0, 5.2))
	assert_eq(enemy.state, EnemyController.AIState.ALERT, "investigar entra em ALERT")
	await _wait_physics(6)
	assert_eq(enemy.state, EnemyController.AIState.SUSPICION, "timeout de ALERT passa a SUSPICION")
	enemy.suspicion_timer = 0.05
	await _wait_physics(6)
	assert_eq(enemy.state, EnemyController.AIState.PATROL, "SUSPICION expira de volta a PATROL")


func test_searching_then_returning_to_patrol() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	var alerts: Array[StringName] = []
	enemy.enemy_alert.connect(
		func(state_name: StringName) -> void: alerts.append(state_name)
	)

	enemy.last_known_position = Vector3(6.5, 0.0, 4.0)
	enemy.max_search_time = 0.05
	enemy.max_return_time = 0.05
	enemy.change_state(&"SEARCHING")
	await _wait_physics(2)
	assert_eq(enemy.state, EnemyController.AIState.SEARCHING, "entrou em SEARCHING")

	var returned := await _wait_until(
		func() -> bool:
			return (
				enemy.state == EnemyController.AIState.PATROL
				and alerts.has(&"RETURNING")
			),
		80
	)
	assert_true(returned, "SEARCHING -> RETURNING -> PATROL após timeouts")
	assert_true(alerts.has(&"SEARCHING"), "alerta SEARCHING emitido")
	assert_true(alerts.has(&"RETURNING"), "alerta RETURNING emitido")


func test_patrol_moves_between_waypoints_and_waits() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	var start := Vector3(5.0, 0.0, 4.0)
	await _place_player(Vector3(9.0, PLAYER_GROUND_Y, 9.0))
	_reset_enemy(start, 0.0)
	enemy.patrol_origin = start
	enemy.patrol_points = [Vector3(6.5, 0.0, 4.0), start]
	enemy.patrol_point_index = 0
	enemy.patrol_wait_time = 0.15
	enemy.change_state(&"SUSPICION")
	enemy.change_state(&"PATROL")

	var arrived := await _wait_until(
		func() -> bool: return enemy.patrol_point_index == 1, 200
	)
	assert_true(arrived, "patrulha alcança o waypoint e avança o índice")
	var arrival_x := enemy.global_position.x
	assert_gt(arrival_x, start.x + 0.5, "inimigo percorreu o caminho até o waypoint")

	await _wait_physics(3)
	assert_gt(
		enemy.global_position.x, arrival_x - 0.08, "durante a espera não inicia retorno"
	)
	await _wait_physics(30)
	assert_lt(
		enemy.global_position.x, arrival_x - 0.05, "após a espera segue para o próximo ponto"
	)


func test_capture_emits_signal_flees_and_returns_to_patrol() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	var captured: Array[Node3D] = []
	enemy.enemy_captured.connect(
		func(target: Node3D) -> void: captured.append(target)
	)

	_reset_enemy(Vector3(5.0, 0.0, 4.0), 0.0)
	await _place_player(Vector3(5.0, PLAYER_GROUND_Y, 2.6))
	enemy.capture_delay = 0.1
	enemy.flee_duration = 0.6
	enemy.change_state(&"CHASE")

	var did_capture := await _wait_until(
		func() -> bool: return not captured.is_empty(), 40
	)
	assert_true(did_capture, "captura emite enemy_captured após capture_delay")
	if not captured.is_empty():
		assert_eq(captured[0], _player as Node3D, "alvo capturado é o player")
	assert_eq(captured.size(), 1, "captura emitida uma única vez")
	assert_eq(enemy.state, EnemyController.AIState.FLEE, "após captura foge")
	var distance_before_flee := enemy.horizontal_distance_to(_player.global_position)
	await _wait_physics(20)
	assert_gt(
		enemy.horizontal_distance_to(_player.global_position),
		distance_before_flee + 0.05,
		"fuga afasta o inimigo do player"
	)
	var back_to_patrol := await _wait_until(
		func() -> bool: return enemy.state == EnemyController.AIState.PATROL, 80
	)
	assert_true(back_to_patrol, "fuga termina e volta a PATROL")


func test_enemy_body_collides_with_obstacle_wall() -> void:
	if _enemy == null or _player == null:
		return

	var enemy := _enemy
	# Suprime a checagem de visão para permanecer em CHASE durante o teste de colisão.
	enemy._vision_check_timer = -1000.0
	_reset_enemy(Vector3(-4.0, 0.0, 0.0), 0.0)
	enemy._vision_check_timer = -1000.0
	await _place_player(Vector3(-7.5, PLAYER_GROUND_Y, 0.0))
	enemy.change_state(&"CHASE")

	var hit_wall := await _wait_until(
		func() -> bool: return enemy.is_on_wall(), 120
	)
	assert_true(hit_wall, "cápsula do inimigo colide com a parede (Wall em x=-6)")
	assert_between(
		enemy.global_position.x,
		-5.55,
		-5.15,
		"centro do inimigo para antes da face leste da parede (x≈-5,35)"
	)
	assert_gt(enemy.global_position.x, -7.5, "inimigo não atravessa a parede")


func _reset_enemy(pos: Vector3, yaw: float) -> void:
	if _enemy == null:
		return
	_enemy.global_position = pos
	_enemy.velocity = Vector3.ZERO
	_enemy.rotation = Vector3(0.0, yaw, 0.0)
	_enemy.patrol_origin = pos
	_enemy.patrol_points = [pos]
	_enemy.patrol_point_index = 0
	_enemy._perception_level = 0.0
	_enemy._has_line_of_sight = false
	_enemy._vision_check_timer = _enemy._get_vision_check_interval()
	_enemy.spotted_player = null
	_enemy.last_known_position = Vector3.ZERO
	_enemy.suspicion_timer = 0.0
	_enemy.capture_timer = 0.0
	_enemy.change_state(&"SUSPICION")
	_enemy.change_state(&"PATROL")
	_enemy.suspicion_timer = 0.0


func _place_player(pos: Vector3) -> void:
	if _player == null:
		return
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	await _wait_physics(2)


func _wait_physics(frames: int) -> void:
	for _i in frames:
		await get_tree().physics_frame


func _wait_until(predicate: Callable, max_frames: int) -> bool:
	for _i in max_frames:
		if predicate.call():
			return true
		await get_tree().physics_frame
	return predicate.call()


func _release_all() -> void:
	for action in [&"move_left", &"move_right", &"move_up", &"move_down", &"sprint", &"crouch", &"dodge"]:
		Input.action_release(action)
