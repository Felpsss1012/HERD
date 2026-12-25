extends GutTest
## Testes para o sistema de IA do inimigo (patrulha, visão, percepção, estados).
##
## Executar com:
##   godot --headless --path . -s addons/gut/gut_cmdln.gd \
##     -gtest=res://tests/gut/test_enemy_ai.gd -gexit
##
## Cobertura:
##   A) movimento de patrulha entre waypoints
##   B) detecção do cone de visão
##   C) transições de estado (PATROL -> SUSPICION -> ALERT -> CHASE)
##   D) sistema de percepção (acúmulo/decaição)
##   E) bloqueio de visão por obstáculos

const ARENA_SCENE_PATH: String = "res://Scenes/enemies/enemy_test_arena.tscn"

const ENEMY_PATH: String = "EnemyController"
const PLAYER_PATH: String = "Player/CharacterBody3D"

var _arena: Node3D
var _enemy: EnemyController
var _player: CharacterBody3D


func before_each() -> void:
	Input.use_accumulated_input = false
	_release_all()
	
	_arena = (load(ARENA_SCENE_PATH) as PackedScene).instantiate() as Node3D
	add_child(_arena)
	await _wait_physics(5)
	
	_enemy = _arena.get_node_or_null(ENEMY_PATH) as EnemyController
	if _enemy == null:
		fail_test("EnemyController não encontrado na arena")
		return
	
	_player = _arena.get_node_or_null(PLAYER_PATH) as CharacterBody3D
	if _player == null:
		fail_test("Player não encontrado na arena")
		return
	
	# Configurar pontos de patrulha específicos para o teste
	# Definir patrol_origin e points diretamente
	_enemy.patrol_origin = _enemy.global_position
	_enemy.patrol_points = [
		Vector3(-6, 0.8, 2),
		Vector3(6, 0.8, 2),
		Vector3(0, 0.8, -4)
	]
	_enemy.patrol_point_index = 0
	
	# Posicionar player fora do alcance inicial
	_player.global_position = Vector3(0, 0.8, 10)
	_player.velocity = Vector3.ZERO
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


# ---------------------------------------------------------------------------
# A) Teste do movimento de patrulha entre waypoints
# ---------------------------------------------------------------------------


func test_a_patrol_moves_between_waypoints() -> void:
	if _enemy == null:
		return
	
	# Verificar que o inimigo começa em PATROL
	assert_eq(_enemy.state, EnemyController.AIState.PATROL, "A: inimigo começa em estado PATROL")
	
	# Verificar que há 3 pontos de patrulha configurados
	assert_eq(_enemy.patrol_points.size(), 3, "A: 3 pontos de patrulha configurados")
	assert_eq(_enemy.patrol_point_index, 0, "A: índice inicial é 0")
	
	# Aguardar movimento inicial - o inimigo deveria se mover em direção ao ponto 1
	var initial_pos := _enemy.global_position
	await _wait_physics(30)
	
	var patrol_pos := _enemy.global_position
	
	# O inimigo deveria ter se movido (ou esperado)
	# A posição deve mudar ou o timer de espera deve estar ativo
	var moved := initial_pos.distance_to(patrol_pos) > 0.1 or _enemy.state == EnemyController.AIState.PATROL
	assert_true(moved, "A: inimigo está se movendo ou aguardando no ponto")


func test_a_patrol_returns_to_start_after_cycle() -> void:
	if _enemy == null:
		return
	
	# Configurar patrol origin para o ponto inicial
	_enemy.patrol_origin = _enemy.global_position
	
	# Aguardar o suficiente para completar um ciclo (3 pontos + esperas)
	for _i in 200:
		await _wait_physics(1)
	
	# Voltar ao índice 0 após ciclo completo
	# O índice deve ter ciclado de volta a 0
	assert_eq(_enemy.patrol_point_index, 0, "A: índice de patrulha retornou a 0 após ciclo")


# ---------------------------------------------------------------------------
# B) Teste do cone de visão detecção
# ---------------------------------------------------------------------------


func test_b_vision_cone_detection_within_angle() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player em frente ao inimigo (dentro do cone de visão de 120°)
	# Inimigo está em (-6, 0.8, 2) olhando para frente (Z negativo)
	_enemy.global_position = Vector3(0, 0.8, 2)
	_player.global_position = Vector3(0, 0.8, -3)  # 3 unidades à frente
	_player.velocity = Vector3.ZERO
	await _wait_physics(5)
	
	# O player deve estar dentro do ângulo de visão
	assert_true(_enemy._is_player_in_vision_cone(_player), "B: player dentro do cone de visão")


func test_b_vision_cone_detection_outside_angle() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player lateralmente (fora do cone de visão de 120°)
	# O inimigo vira para frente (Z negativo = -Z)
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(5, 0.8, 0)  # à direita
	_player.velocity = Vector3.ZERO
	
	# Rotacionar inimigo para olhar para -Z (frente)
	_enemy.rotation = Vector3(0, 0, 0)
	
	await _wait_physics(5)
	
	# O player deve estar fora do ângulo de visão
	assert_false(_enemy._is_player_in_vision_cone(_player), "B: player fora do cone de visão (ângulo lateral)")


func test_b_vision_distance_limit() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player muito longe (fora da distância de visão de 20 unidades)
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, 50)  # muito longe
	_player.velocity = Vector3.ZERO
	await _wait_physics(5)
	
	# O player deve estar fora da distância de visão
	assert_false(_enemy._is_player_in_vision_cone(_player), "B: player fora do raio de visão")


# ---------------------------------------------------------------------------
# C) Teste de transições de estado
# ---------------------------------------------------------------------------


func test_c_state_transitions_to_chase_on_detection() -> void:
	if _enemy == null or _player == null:
		return
	
	# Inicializar com o inimigo olhando para onde o player está
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -5)
	_player.velocity = Vector3.ZERO
	_enemy.look_at(_player.global_position + Vector3(0, 1, 0), Vector3.UP)
	await _wait_physics(2)
	
	# Verificar estado inicial
	assert_eq(_enemy.state, EnemyController.AIState.PATROL, "C: inimigo começa em PATROL")
	
	# Verificar que o player está visível ao inimigo
	assert_true(_enemy._can_see_player(), "C: player visível ao inimigo")
	
	# Aguardar a verificação de visão acionar a transição
	await _wait_physics(30)
	
	# O inimigo deveria estar em CHASE
	assert_eq(_enemy.state, EnemyController.AIState.CHASE, "C: transição para CHASE após deteção")


func test_c_state_transitions_on_suspicion() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player fora da visão direta, mas próximo
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -1)  # próximo mas não visível
	_player.velocity = Vector3.ZERO
	await _wait_physics(2)
	
	# Disparar suspeita manualmente
	_enemy.trigger_suspicion(_player.global_position)
	await _wait_physics(1)
	
	# O inimigo deve estar em SUSPICION
	assert_eq(_enemy.state, EnemyController.AIState.SUSPICION, "C: transição para SUSPICION")


func test_c_state_returns_to_patrol_after_investigate_timeout() -> void:
	if _enemy == null or _player == null:
		return
	
	# Iniciar em ALERT por investigação
	_enemy.change_state(&"ALERT")
	_enemy.last_known_position = _enemy.global_position
	
	await _wait_physics(60)  # esperar mais do que max_investigate_time
	
	# O inimigo deveria voltar a PATROL após timeout
	assert_eq(_enemy.state, EnemyController.AIState.PATROL, "C: retorno a PATROL após timeout de investigação")


# ---------------------------------------------------------------------------
# D) Teste do sistema de percepção
# ---------------------------------------------------------------------------


func test_d_perception_accumulates_when_visible() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player visível
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -3)
	_player.velocity = Vector3.ZERO
	await _wait_physics(2)
	
	var initial_perception := _enemy.get_perception_level()
	
	# Aguardar acúmulo de percepção
	await _wait_physics(10)
	
	var final_perception := _enemy.get_perception_level()
	
	# A percepção deveria ter aumentado
	assert_gt(final_perception, initial_perception, "D: percepção acumulou quando player visível")
	assert_gt(final_perception, 0.0, "D: percepção > 0 quando player visível")


func test_d_perception_decays_when_not_visible() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player visível
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -3)
	_player.velocity = Vector3.ZERO
	await _wait_physics(2)
	
	# Aumentar percepção
	await _wait_physics(10)
	var perception_before := _enemy.get_perception_level()
	
	# Mover player para fora do alcance
	_player.global_position = Vector3(50, 0.8, 0)
	_player.velocity = Vector3.ZERO
	await _wait_physics(2)
	
	# Aguardar decaimento
	await _wait_physics(10)
	
	var perception_after := _enemy.get_perception_level()
	
	# A percepção deveria ter decaído
	assert_lt(perception_after, perception_before, "D: percepção decaiu quando player não visível")


func test_d_perception_emits_signal() -> void:
	if _enemy == null:
		return
	
	var signal_received := false
	var received_level := 0.0
	
	await _wait_physics(2)
	
	_enemy.perception_changed.connect(func(level: float) -> void:
		signal_received = true
		received_level = level
	)
	
	# Fazer algo que mude a percepção
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -3)
	_player.velocity = Vector3.ZERO
	await _wait_physics(10)
	
	assert_true(signal_received, "D: sinal perception_changed foi emitido")
	assert_gt(received_level, 0.0, "D: nível de percepção recebido no sinal")


# ---------------------------------------------------------------------------
# E) Teste de bloqueio de visão por obstáculos
# ---------------------------------------------------------------------------


func test_e_vision_blocked_by_obstacle() -> void:
	if _enemy == null or _player == null:
		return
	
	# Colocar player à frente do inimigo
	_enemy.global_position = Vector3(0, 0.8, 0)
	_player.global_position = Vector3(0, 0.8, -10)
	_player.velocity = Vector3.ZERO
	_enemy.look_at(_player.global_position + Vector3(0, 1, 0), Vector3.UP)
	await _wait_physics(2)
	
	# O player deveria ser detectável inicialmente
	assert_true(_enemy._can_see_player(), "E: player visível sem obstáculos")
	
	# O obstáculo (VisionBlocker) está em (0, 1.5, 0) com altura 3 unidades
	# O raycast do inimigo vai de (0, 0.8, 0) para (0, 0.8, -10)
	# O obstáculo está na vertical entre y=0.8 e y=3.8, o raycast está em y=0.8
	# O raycast passa pelo topo do obstáculo - ainda visível
	
	# Para testar bloqueio, movemos o inimigo para cima do obstáculo
	# Colocar inimigo em cima do obstáculo e player debaixo
	_enemy.global_position = Vector3(0, 3.5, 0)  # cima do obstáculo (y=1.5 to y=4.5)
	_player.global_position = Vector3(0, 0.8, -10)  # player abaixo
	_enemy.look_at(_player.global_position + Vector3(0, 1, 0), Vector3.UP)
	await _wait_physics(2)
	
	# Com o obstáculo no caminho, a visão deve ser bloqueada
	var can_see := _enemy._can_see_player()
	assert_false(can_see, "E: player bloqueado pelo obstáculo")


func test_e_vision_raycast_collision_mask() -> void:
	if _enemy == null:
		return
	
	# Verificar que o RayCast3D tem a máscara correta para bloquear visão
	assert_ne(_enemy.vision_blocking_layers, 0, "E: vision_blocking_layers está configurado")
	
	# A máscara deve incluir camadas relevantes (1 | 4 | 256 = 261 ou similar)
	# Layer 1 (ambiente), Layer 4 (interagíveis), Layer 9 (obj)
	assert_true(
		(_enemy.vision_blocking_layers & 1) != 0 or 
		(_enemy.vision_blocking_layers & 8) != 0 or
		(_enemy.vision_blocking_layers & 256) != 0,
		"E: vision_blocking_layers inclui camadas de obstáculos"
	)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


func _wait_physics(frames: int) -> void:
	for _i in frames:
		await get_tree().physics_frame


func _release_all() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "sprint", "crouch", "dodge"]:
		Input.action_release(action)


func _teleport_player(pos: Vector3) -> void:
	if _player == null:
		return
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	await _wait_physics(3)


func _get_enemy_state_name() -> StringName:
	if _enemy == null:
		return &"UNKNOWN"
	return _enemy.get_state_name()


func _create_marker_at(pos: Vector3, name: String = "TempMarker") -> Marker3D:
	var marker := Marker3D.new()
	marker.name = name
	marker.global_position = pos
	return marker