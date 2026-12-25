# enemy_controller.gd
extends CharacterBody3D
class_name EnemyController

## Controlador de inimigo para o HERD.
## Implementa sistema de percepção e furtividade (MVP) usando State Pattern.
## 
## Estados: PATROL -> SUSPICION -> ALERT -> CHASE -> SEARCHING -> RETURNING -> PATROL
##
## Camada de física: 3 (inimigos) = layer 8
## Detecta: Camada 2 (player) = layer 4

## === CONFIGURAÇÕES EXPORTADAS (Balanceáveis) ===
@export_group("Percepção")

## Ângulo do cone de visão (graus)
@export var sight_angle: float = 120.0

## Distância máxima de visão
@export var sight_distance: float = 20.0

## Quanto do alvo deve estar visível (>= threshold = detectado)
@export var detection_threshold: float = 0.7

## Reduz visibilidade quando player agacha (multiplicador)
@export var crouch_penalty: float = 0.5

## Taxa de acumulação de percepção (por segundo)
@export var perception_accumulation_rate: float = 0.5

## Taxa de decaimento de percepção (por segundo)
@export var perception_decay_rate: float = 0.2

## Limiar para entrar em SUSPICION
@export var suspicion_threshold: float = 0.3

## Limiar para entrar em CHASE (deteção direta)
@export var detection_threshold_direct: float = 0.7

## Camadas que bloqueiam a visão (obstáculos) - bitmasks das layers
## Layer 1 (ambiente) = 1, Layer 4 (interagíveis) = 8, Layer 9 (obj) = 256
@export var vision_blocking_layers: int = 265

## Frequência de verificação de visão (Hz)
@export var vision_check_frequency: float = 5.0

@export_group("Movimento")

## Velocidade de caminhada
@export var walk_speed: float = 2.0

## Velocidade de corrida
@export var run_speed: float = 4.0

## Aceleração
@export var acceleration: float = 8.0

## Desaceleração
@export var deceleration: float = 10.0

## Distância máxima do ponto inicial para patrulha
@export var max_patrol_distance: float = 8.0

## Velocidade de patrulha
@export var patrol_speed: float = 1.5

## Velocidade de perseguição
@export var chase_speed: float = 5.0

## Velocidade de investigação
@export var investigate_speed: float = 2.0

## Velocidade de retorno
@export var return_speed: float = 2.5

@export_group("Combate")

## Alcance de captura
@export var capture_range: float = 1.5

## Tempo para capturar quando em alcance
@export var capture_delay: float = 2.0

@export_group("Patrulha")

## Tempo de espera em cada ponto de patrulha
@export var patrol_wait_time: float = 1.5

## Pontos de patrulha personalizados (vazio = gera automático)
@export var custom_patrol_points: Array[Vector3] = []

@export_group("Tempos de Estado")

## Tempo máximo em ALERT antes de voltar a PATROL
@export var max_investigate_time: float = 5.0

## Tempo máximo em SEARCHING antes de entrar em RETURNING
@export var max_search_time: float = 8.0

## Tempo máximo em RETURNING antes de voltar a PATROL
@export var max_return_time: float = 10.0

## Velocidade de fuga
@export var flee_speed: float = 3.5

@export_group("Debug")

## Desenha gizmo do cone de visão no editor
@export var draw_vision_gizmo: bool = true

## Mostra cone de visão em tempo de execução
@export var show_vision_cone_runtime: bool = false

## === SINAIS ===
## Emitido quando o inimigo detecta o player diretamente
signal enemy_spotted(target: Node3D)

## Emitido quando o estado de alerta muda
signal enemy_alert(state: StringName)

## Emitido quando o inimigo captura o player
signal enemy_captured(target: Node3D)

## Emitido quando o nível de percepção muda
signal perception_changed(ratio: float)

## === ESTADOS ===
enum AIState  { 
	PATROL, 
	SUSPICION, 
	ALERT, 
	CHASE, 
	SEARCHING, 
	RETURNING, 
	FLEE 
}

## === VARIÁVEIS INTERNAS ===
var state: AIState = AIState.PATROL
var spotted_player: Node3D = null
var last_known_position: Vector3 = Vector3.ZERO
var suspicion_timer: float = 0.0
var capture_timer: float = 0.0
var patrol_point_index: int = 0
var patrol_points: Array[Vector3] = []
var patrol_origin: Vector3 = Vector3.ZERO

## Percepção acumulada (0.0 a 1.0)
var _perception_level: float = 0.0

## Timer para verificação de visão (5Hz)
var _vision_check_timer: float = 0.0

## Última posição onde o player foi visto
var _last_seen_position: Vector3 = Vector3.ZERO

## Tempo no estado atual
var _state_timer: float = 0.0

## Referência ao NavigationAgent3D
@onready var _navigation_agent: NavigationAgent3D = $NavigationAgent3D if has_node("NavigationAgent3D") else null

## Velocity property wrapper around linear_velocity for convenient access
var velocity: Vector3:
    get:
        return linear_velocity
    set(value):
        linear_velocity = value

## Referência ao DetectionZone
@onready var _detection_zone: Area3D = $DetectionZone if has_node("DetectionZone") else null

## Referências aos estados (State Pattern)
var _states: Dictionary = {}
var _current_state: int = -1

## RayCast3D para verificação de linha de visão
@onready var _vision_raycast: RayCast3D = $VisionRayCast if has_node("VisionRayCast") else null

## Nó para visualização do cone de visão (opcional)
@onready var _vision_cone_mesh: MeshInstance3D = $VisionCone if has_node("VisionCone") else null

## === FUNÇÕES DE INICIALIZAÇÃO ===

func _ready() -> void:
	_setup_physics_layers()
	patrol_origin = global_position
	_setup_patrol_points()
	_setup_states()
	_setup_vision_cone()
	change_state(&"PATROL")
	
	if _vision_raycast != null:
		_vision_raycast.collision_mask = vision_blocking_layers
		_vision_raycast.enabled = true
	
	if _detection_zone != null:
		_detection_zone.body_entered.connect(_on_detection_zone_body_entered.bind())
		_detection_zone.body_exited.connect(_on_detection_zone_body_exited.bind())
	
	# Configure NavigationAgent3D
	if _navigation_agent != null:
		_navigation_agent.navigation_layers = 1
		_navigation_agent.path_desired_distance = 0.5
		_navigation_agent.max_speed = chase_speed
		_navigation_agent.target_position = global_position


func _setup_physics_layers() -> void:
	collision_layer = 8  # 2^3 = layer 3 (inimigos)
	collision_mask = 1 | 2 | 4  # ambiente, player, interagíveis


func _setup_patrol_points() -> void:
	if custom_patrol_points.size() > 0:
		patrol_points = custom_patrol_points.duplicate()
	else:
		var distance := minf(max_patrol_distance, 5.0)
		patrol_points = [
			patrol_origin + Vector3(distance, 0, 0),
			patrol_origin + Vector3(0, 0, -distance),
			patrol_origin + Vector3(-distance, 0, 0),
			patrol_origin + Vector3(0, 0, distance)
		]


func _setup_states() -> void:
	_states = {
		AIState.PATROL: PatrolState.new(),
		AIState.SUSPICION: SuspicionState.new(),
		AIState.ALERT: AlertState.new(),
		AIState.CHASE: ChaseState.new(),
		AIState.SEARCHING: SearchingState.new(),
		AIState.RETURNING: ReturningState.new(),
		AIState.FLEE: FleeState.new(),
	}

	for state_obj in _states.values():
		state_obj.controller = self


func _setup_vision_cone() -> void:
	if _vision_cone_mesh == null:
		return

	_vision_cone_mesh.visible = show_vision_cone_runtime

	var cone_mesh := _vision_cone_mesh.mesh as CylinderMesh
	if cone_mesh != null:
		var half_angle := deg_to_rad(minf(sight_angle, 160.0) / 2.0)
		cone_mesh.top_radius = 0.0
		cone_mesh.height = sight_distance
		cone_mesh.bottom_radius = sight_distance * tan(half_angle)

## === MÁQUINA DE ESTADOS ===
func change_state(new_state: StringName) -> void:
	if not AIState.has(String(new_state)):
		push_warning("Estado inválido: %s" % new_state)
		return

	if _states.has(_current_state):
		_states[_current_state].exit()

	state = AIState[String(new_state)]
	_current_state = state
	_state_timer = 0.0

	if _states.has(_current_state):
		_states[_current_state].enter()

	enemy_alert.emit(new_state)

func _physics_process(delta: float) -> void:
	_state_timer += delta
	
	# Update perception system
	_update_perception(delta)
	
	# Vision check at 5Hz
	_vision_check_timer += delta
	var vision_check_interval := 1.0 / vision_check_frequency
	if _vision_check_timer >= vision_check_interval:
		_vision_check_timer = 0.0
		_check_vision()
	
	if _current_state != null and _states.has(_current_state):
		_states[_current_state].update(delta)
	
	# Update vision cone visibility
	if _vision_cone_mesh != null and show_vision_cone_runtime:
		_vision_cone_mesh.visible = true
		_vision_cone_mesh.global_rotation = global_rotation
		_vision_cone_mesh.global_position = global_position + Vector3(0, 1.0, 0)
	elif _vision_cone_mesh != null:
		_vision_cone_mesh.visible = false


## === SISTEMA DE PERCEPÇÃO ===

func _update_perception(delta: float) -> void:
	var player := _get_player()
	if player == null or not is_instance_valid(player):
		# Decay perception when no player
		if _perception_level > 0.0:
			_perception_level = max(0.0, _perception_level - perception_decay_rate * delta)
			emit_signal("perception_changed", _perception_level)
		return
	
	# Check if player is in vision cone (rough check without raycast)
	var in_vision_cone := _is_player_in_vision_cone(player)
	
	if in_vision_cone:
		# Accumulate perception
		var visibility := get_visibility_ratio(player)
		_perception_level = min(1.0, _perception_level + perception_accumulation_rate * visibility * delta)
	else:
		# Decay perception
		_perception_level = max(0.0, _perception_level - perception_decay_rate * delta)
	
	emit_signal("perception_changed", _perception_level)


func _is_player_in_vision_cone(player: CharacterBody3D) -> bool:
	var to_target := player.global_position - global_position
	var distance := to_target.length()
	
	if distance > sight_distance:
		return false
	
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() > 0.0001:
		forward = forward.normalized()
		var target_dir := to_target.normalized()
		target_dir.y = 0.0
		
		var angle_diff := rad_to_deg(forward.angle_to(target_dir))
		if angle_diff > sight_angle / 2.0:
			return false
	
	return true


func _check_vision() -> void:
	var player := _get_player()
	if player == null or not is_instance_valid(player):
		return
	
	if _can_see_player():
		# Direct detection
		_last_seen_position = player.global_position
		last_known_position = player.global_position
		spotted_player = player
		_perception_level = 1.0
		emit_signal("perception_changed", 1.0)
		emit_signal("enemy_spotted", player)
		
		# State transitions based on current state
		match state:
			AIState.PATROL, AIState.SUSPICION, AIState.ALERT:
				change_state(&"CHASE")
			AIState.SEARCHING:
				change_state(&"CHASE")
			AIState.RETURNING:
				change_state(&"CHASE")
	else:
		# Lost sight of player
		if spotted_player != null:
			spotted_player = null
			# Transition from CHASE to SEARCHING
			if state == AIState.CHASE:
				change_state(&"SEARCHING")


## === DETECÇÃO DE PERCEPÇÃO ===

## Verifica se o player está dentro do cone de visão e visível (com raycast)
func _can_see_player() -> bool:
	var player := _get_player()
	if player == null or not is_instance_valid(player):
		return false
	
	# 1. Verificar distância
	var to_target := player.global_position - global_position
	var distance := to_target.length()
	if distance > sight_distance:
		return false
	
	# 2. Verificar ângulo (cone de visão)
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() > 0.0001:
		forward = forward.normalized()
		var target_dir := to_target.normalized()
		target_dir.y = 0.0
		
		var angle_diff := rad_to_deg(forward.angle_to(target_dir))
		if angle_diff > sight_angle / 2.0:
			return false
	
	# 3. Verificar linha de visão (raycast)
	if is_instance_valid(_vision_raycast):
		_vision_raycast.target_position = to_target
		_vision_raycast.force_raycast_update()
		
		if _vision_raycast.is_colliding():
			var collider := _vision_raycast.get_collider()
			if collider == player or (collider is Node3D and collider.get_parent() == player):
				# Linha de visão livre para o player
				var visibility := get_visibility_ratio(player)
				return visibility >= detection_threshold_direct
		else:
			# Raycast não colidiu com nada - visão livre até a distância máxima
			var visibility := get_visibility_ratio(player)
			return visibility >= detection_threshold_direct
	
	# Fallback sem raycast
	var visibility := get_visibility_ratio(player)
	return visibility >= detection_threshold_direct


## Obtém o player do grupo "player"
func _get_player() -> CharacterBody3D:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0] as CharacterBody3D


## Calcula a razão de visibilidade do alvo (0.0 a 1.0)
func get_visibility_ratio(target: CharacterBody3D) -> float:
	var ratio := 1.0
	
	# Reduz visibilidade se agachado
	if target.has_method("is_physically_crouched"):
		if target.is_physically_crouched():
			ratio *= crouch_penalty
	
	# Redução baseada na distância (metade da distância = início da redução)
	var distance := global_position.distance_to(target.global_position)
	if distance > sight_distance * 0.5:
		var dist_factor := 1.0 - (distance - sight_distance * 0.5) / (sight_distance * 0.5)
		ratio *= clamp(dist_factor, 0.1, 1.0)
	
	return ratio


## === CALLBACKS DE DETECÇÃO ===

func _on_detection_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		# Player entrou na zona de proximidade
		if state == AIState.PATROL:
			trigger_suspicion(body.global_position)


func _on_detection_zone_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		# Player saiu da zona de proximidade
		pass


## === GIZMO DE DEBUG (VISION CONE) ===

func _draw_vision_cone() -> void:
	if not draw_vision_gizmo or not Engine.is_editor_hint():
		return
	
	# Desenha o cone de visão no editor
	var half_angle := deg_to_rad(sight_angle / 2.0)
	var segments := 16
	var color_detect := Color(1.0, 0.2, 0.2, 0.3)  # Vermelho translúcido
	var color_edge := Color(1.0, 0.5, 0.0, 0.8)    # Laranja para bordas
	
	# Pontos do cone
	var points: Array[Vector3] = [Vector3.ZERO]
	
	for i in range(segments + 1):
		var angle := -half_angle + (half_angle * 2.0 * i / segments)
		var dir := Vector3(sin(angle), 0.0, -cos(angle))
		points.append(dir * sight_distance)
	
## Override do _draw para gizmo no editor
func _draw() -> void:
	if draw_vision_gizmo:
		_draw_vision_cone()


## === MÉTODOS PÚBLICOS PARA INTEGRAÇÃO EXTERNA ===

## Força o inimigo a entrar em suspeita (ex: ouviu barulho)
func trigger_suspicion(at_position: Vector3) -> void:
	last_known_position = at_position
	if state == AIState.PATROL:
		suspicion_timer = 3.0
		change_state(&"SUSPICION")


## Força o inimigo a entrar em alerta (ex: viu cadáver)
func trigger_alert(at_position: Vector3) -> void:
	last_known_position = at_position
	if state == AIState.PATROL or state == AIState.SUSPICION:
		change_state(&"ALERT")


## Força o inimigo a investigar uma posição
func investigate_position(at_position: Vector3) -> void:
	last_known_position = at_position
	if state == AIState.PATROL or state == AIState.SUSPICION:
		change_state(&"ALERT")


## Retorna o estado atual como StringName
func get_state_name() -> StringName:
	match state:
		AIState.PATROL: return &"PATROL"
		AIState.SUSPICION: return &"SUSPICION"
		AIState.ALERT: return &"ALERT"
		AIState.CHASE: return &"CHASE"
		AIState.SEARCHING: return &"SEARCHING"
		AIState.RETURNING: return &"RETURNING"
		AIState.FLEE: return &"FLEE"
		_: return &"PATROL"


## Verifica se o inimigo está em estado de combate/perseguição
func is_combat_state() -> bool:
	return state == AIState.CHASE or state == AIState.SEARCHING


## Verifica se o inimigo pode ver uma posição específica
func can_see_position(position: Vector3) -> bool:
	var to_target := position - global_position
	var distance := to_target.length()
	
	if distance > sight_distance:
		return false
	
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() > 0.0001:
		forward = forward.normalized()
		var target_dir := to_target.normalized()
		target_dir.y = 0.0
		
		var angle_diff := rad_to_deg(forward.angle_to(target_dir))
		if angle_diff > sight_angle / 2.0:
			return false
	
	if is_instance_valid(_vision_raycast):
		_vision_raycast.target_position = to_target
		_vision_raycast.force_raycast_update()
		return not _vision_raycast.is_colliding()
	
	return true


## Retorna o nível atual de percepção (0.0 a 1.0)
func get_perception_level() -> float:
	return _perception_level


## Define alvo para o NavigationAgent3D
func set_navigation_target(target: Vector3) -> void:
	if _navigation_agent != null:
		_navigation_agent.target_position = target


## Obtém o próximo ponto do caminho do NavigationAgent3D
func get_next_path_point() -> Vector3:
	if _navigation_agent != null and _navigation_agent.get_next_path_position() != Vector3.ZERO:
		return _navigation_agent.get_next_path_position()
	return Vector3.ZERO


## Verifica se o NavigationAgent3D tem caminho válido
func has_valid_path() -> bool:
	if _navigation_agent != null:
		return _navigation_agent.get_next_path_position() != Vector3.ZERO
	return false
