# enemy_controller.gd
extends CharacterBody3D
class_name EnemyController

## Controlador de inimigo do HERD (010.1-010.6).
##
## A percepção é atualizada em baixa frequência (`vision_check_frequency`);
## as decisões de percepção e a movimentação dos estados rodam por passo de
## física. A movimentação central (gravidade, orientação e um único
## `move_and_slide()`) fica neste controlador.
##
## Camadas 3D (bit = 2^(N-1)):
## 1 ambiente = 1, 2 player = 2, 3 inimigos = 4, 4 interagíveis = 8, 9 objetos = 256

@export_group("Percepção")
## Ângulo total do cone de visão (graus).
@export var sight_angle: float = 120.0
## Distância máxima de visão (unidades).
@export var sight_distance: float = 20.0
## Multiplicador de visibilidade quando o player está fisicamente agachado.
@export var crouch_penalty: float = 0.5
## Taxa de acúmulo de percepção por segundo (com visão livre).
@export var perception_accumulation_rate: float = 0.5
## Taxa de decaimento de percepção por segundo (sem visão).
@export var perception_decay_rate: float = 0.2
## Percepção mínima para entrar em SUSPICION.
@export var suspicion_threshold: float = 0.3
## Percepção mínima para iniciar CHASE.
@export var detection_threshold_direct: float = 0.7
## Camadas que bloqueiam a visão (1 + 8 + 256).
@export_flags_3d_physics var vision_blocking_layers: int = 265
## Frequência da checagem de cone + raycast (Hz).
@export var vision_check_frequency: float = 5.0
## Altura dos olhos do inimigo, acima da origem (pés).
@export var eye_height: float = 1.6
## Altura do ponto observado no alvo, acima da origem do alvo.
@export var target_height: float = 1.0

@export_group("Movimento")
@export var acceleration: float = 8.0
@export var deceleration: float = 10.0
@export var max_patrol_distance: float = 8.0
@export var patrol_speed: float = 1.5
@export var chase_speed: float = 5.0
@export var investigate_speed: float = 2.0
@export var return_speed: float = 2.5
@export var arrival_radius: float = 0.5
@export var turn_speed: float = 8.0

@export_group("Combate")
@export var capture_range: float = 1.5
@export var capture_delay: float = 2.0

@export_group("Patrulha")
@export var patrol_wait_time: float = 1.5
## Pontos de patrulha personalizados (vazio = gera ao redor da origem).
@export var custom_patrol_points: Array[Vector3] = []

@export_group("Tempos de Estado")
@export var max_investigate_time: float = 5.0
@export var max_search_time: float = 8.0
@export var max_return_time: float = 10.0
@export var flee_speed: float = 3.5
@export var flee_duration: float = 3.0

@export_group("Debug")
## Mostra o cone de visão em tempo de execução.
@export var show_vision_cone_runtime: bool = false

signal enemy_spotted(target: Node3D)
signal enemy_alert(state: StringName)
signal enemy_captured(target: Node3D)
signal perception_changed(ratio: float)

enum AIState {
	PATROL,
	SUSPICION,
	ALERT,
	CHASE,
	SEARCHING,
	RETURNING,
	FLEE,
}

var state: AIState = AIState.PATROL
var spotted_player: Node3D = null
var last_known_position: Vector3 = Vector3.ZERO
var suspicion_timer: float = 0.0
var capture_timer: float = 0.0
var patrol_point_index: int = 0
var patrol_points: Array[Vector3] = []
var patrol_origin: Vector3 = Vector3.ZERO

var _perception_level: float = 0.0
var _vision_check_timer: float = 0.0
var _last_seen_position: Vector3 = Vector3.ZERO
var _state_timer: float = 0.0
var _has_line_of_sight: bool = false
var _cached_player: CharacterBody3D = null
var _states: Dictionary = {}
var _current_state: int = -1

@onready var _navigation_agent: NavigationAgent3D = get_node_or_null(
	"NavigationAgent3D"
) as NavigationAgent3D
@onready var _detection_zone: Area3D = get_node_or_null("DetectionZone") as Area3D
@onready var _vision_cone_mesh: MeshInstance3D = get_node_or_null("VisionCone") as MeshInstance3D


func _ready() -> void:
	_setup_physics_layers()
	patrol_origin = global_position
	_setup_patrol_points()
	_setup_states()
	_setup_vision_cone()
	_setup_navigation_agent()
	change_state(&"PATROL")

	if _detection_zone != null:
		_detection_zone.body_entered.connect(_on_detection_zone_body_entered)

	_vision_check_timer = _get_vision_check_interval()


func _setup_physics_layers() -> void:
	# Camada 3 (inimigos) = bit 4; colide com ambiente, player e interagíveis.
	collision_layer = 4
	collision_mask = 1 | 2 | 8


func _setup_patrol_points() -> void:
	if not custom_patrol_points.is_empty():
		patrol_points = custom_patrol_points.duplicate()
		return

	var distance := minf(max_patrol_distance, 5.0)
	patrol_points = [
		patrol_origin + Vector3(distance, 0.0, 0.0),
		patrol_origin + Vector3(0.0, 0.0, -distance),
		patrol_origin + Vector3(-distance, 0.0, 0.0),
		patrol_origin + Vector3(0.0, 0.0, distance),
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
	for state_id in _states.keys():
		var state_obj := _states[state_id] as EnemyState
		if state_obj != null:
			state_obj.controller = self


func _setup_navigation_agent() -> void:
	if _navigation_agent == null:
		return
	_navigation_agent.navigation_layers = 1
	_navigation_agent.path_desired_distance = 0.5
	_navigation_agent.target_desired_distance = 0.5
	_navigation_agent.max_speed = chase_speed
	_navigation_agent.avoidance_enabled = false
	_navigation_agent.target_position = global_position


func _setup_vision_cone() -> void:
	if _vision_cone_mesh == null:
		return
	_vision_cone_mesh.visible = show_vision_cone_runtime
	var cone_mesh := _vision_cone_mesh.mesh as CylinderMesh
	if cone_mesh == null:
		return

	# Duplica para não compartilhar raios entre instâncias.
	cone_mesh = cone_mesh.duplicate() as CylinderMesh
	var half_angle := deg_to_rad(minf(sight_angle, 160.0) * 0.5)
	cone_mesh.top_radius = 0.0
	cone_mesh.height = sight_distance
	cone_mesh.bottom_radius = sight_distance * tan(half_angle)
	_vision_cone_mesh.mesh = cone_mesh
	# Eixo +Y do cilindro passa a apontar para +Z; a ponta fica no inimigo.
	_vision_cone_mesh.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	_vision_cone_mesh.position = Vector3(0.0, eye_height, -sight_distance * 0.5)


## === MÁQUINA DE ESTADOS ===

func change_state(new_state: StringName) -> void:
	var state_key := String(new_state)
	if not AIState.has(state_key):
		push_warning("Estado inválido: %s" % new_state)
		return

	var target_state: AIState = AIState[state_key]
	if _current_state == target_state:
		return

	var old_state_obj := _states.get(_current_state) as EnemyState
	if old_state_obj != null:
		old_state_obj.exit()

	state = target_state
	_current_state = target_state
	_state_timer = 0.0

	var new_state_obj := _states.get(_current_state) as EnemyState
	if new_state_obj != null:
		new_state_obj.enter()

	enemy_alert.emit(new_state)


func _physics_process(delta: float) -> void:
	_state_timer += delta

	_vision_check_timer += delta
	var check_interval := _get_vision_check_interval()
	if _vision_check_timer >= check_interval:
		_vision_check_timer = 0.0
		_check_vision()

	_update_perception(delta)

	var current_state_obj := _states.get(_current_state) as EnemyState
	if current_state_obj != null:
		current_state_obj.update(delta)
	else:
		steer_toward(Vector3.ZERO, delta, deceleration)

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
	_update_facing(delta)
	_update_vision_cone_visibility()


func _get_vision_check_interval() -> float:
	return 1.0 / maxf(vision_check_frequency, 0.1)


## === PERCEPÇÃO ===

func _check_vision() -> void:
	var player := _get_player()
	_has_line_of_sight = player != null and _can_see_player()

	if _has_line_of_sight and player != null:
		_last_seen_position = player.global_position
		last_known_position = player.global_position
	else:
		spotted_player = null
		if state == AIState.CHASE:
			change_state(&"SEARCHING")


func _update_perception(delta: float) -> void:
	var player := _get_player()
	var previous := _perception_level

	if player != null and _has_line_of_sight:
		var gain := perception_accumulation_rate * get_visibility_ratio(player)
		_perception_level = minf(1.0, _perception_level + gain * delta)
	else:
		_perception_level = maxf(0.0, _perception_level - perception_decay_rate * delta)

	# Em combate, rever o player mantém a detecção máxima.
	if _has_line_of_sight and is_combat_state():
		_perception_level = 1.0

	if not is_equal_approx(previous, _perception_level):
		perception_changed.emit(_perception_level)

	if player == null or not _has_line_of_sight or state == AIState.FLEE:
		return

	if _perception_level >= detection_threshold_direct:
		_start_chase(player)
	elif _perception_level >= suspicion_threshold:
		if state == AIState.PATROL or state == AIState.RETURNING:
			suspicion_timer = 3.0
			change_state(&"SUSPICION")


func _start_chase(player: Node3D) -> void:
	var newly_spotted := spotted_player == null
	spotted_player = player
	_perception_level = 1.0

	if state != AIState.CHASE:
		change_state(&"CHASE")

	if newly_spotted:
		perception_changed.emit(_perception_level)
		enemy_spotted.emit(player)


func _can_see_player() -> bool:
	var player := _get_player()
	if player == null:
		return false
	if not _is_in_vision_cone(player.global_position):
		return false
	var target_point := player.global_position + Vector3.UP * target_height
	return _has_clear_line(target_point, player)


func _is_in_vision_cone(point: Vector3) -> bool:
	var to_target := point - global_position
	to_target.y = 0.0
	if to_target.length() > sight_distance:
		return false

	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var direction := to_target.normalized()
	if forward.length_squared() < 0.0001 or direction.length_squared() < 0.0001:
		return true
	return rad_to_deg(forward.angle_to(direction)) <= sight_angle * 0.5


## Raio dos olhos até `point`. Se `target` é informado, a camada do alvo também
## entra na máscara: o alvo visível é aceito, um obstáculo antes dele bloqueia.
func _has_clear_line(point: Vector3, target: Node = null) -> bool:
	var from := global_position + Vector3.UP * eye_height
	var mask := vision_blocking_layers
	if target is CollisionObject3D:
		mask |= (target as CollisionObject3D).collision_layer
	var query := PhysicsRayQueryParameters3D.create(from, point, mask)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	if target == null:
		return false
	var collider := hit.get("collider") as Node
	if collider == null:
		return false
	return collider == target or target.is_ancestor_of(collider)


func _get_player() -> CharacterBody3D:
	if not is_instance_valid(_cached_player) or not _cached_player.is_in_group(&"player"):
		_cached_player = get_tree().get_first_node_in_group(&"player") as CharacterBody3D
	return _cached_player


## Visibilidade de 0.0 a 1.0 (agachamento e distância).
func get_visibility_ratio(target: CharacterBody3D) -> float:
	if target == null or not is_instance_valid(target):
		return 0.0
	var ratio := 1.0
	if target.has_method("is_physically_crouched") and target.is_physically_crouched():
		ratio *= crouch_penalty

	var half_distance := sight_distance * 0.5
	var distance := horizontal_distance_to(target.global_position)
	if distance > half_distance and half_distance > 0.0:
		var dist_factor := 1.0 - (distance - half_distance) / half_distance
		ratio *= clampf(dist_factor, 0.1, 1.0)
	return ratio


## === MOVIMENTAÇÃO E NAVEGAÇÃO ===

func horizontal_distance_to(point: Vector3) -> float:
	var offset := point - global_position
	offset.y = 0.0
	return offset.length()


## Acelera a velocidade horizontal rumo a `target_velocity` (y preservado).
func steer_toward(target_velocity: Vector3, delta: float, rate: float = 0.0) -> void:
	var used_rate := acceleration if rate <= 0.0 else rate
	velocity.x = move_toward(velocity.x, target_velocity.x, used_rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, used_rate * delta)


func move_toward_point(point: Vector3, speed: float, delta: float) -> void:
	var offset := point - global_position
	offset.y = 0.0
	if offset.length_squared() < 0.0001:
		steer_toward(Vector3.ZERO, delta, deceleration)
		return
	steer_toward(offset.normalized() * speed, delta)


## Usa o caminho do NavigationAgent3D quando a malha está pronta e há caminho.
func move_along_navigation(target: Vector3, speed: float, delta: float) -> bool:
	if _navigation_agent == null or not _is_navigation_map_ready():
		return false
	set_navigation_target(target)
	if _navigation_agent.is_navigation_finished() or not _navigation_agent.is_target_reachable():
		return false
	var next_point := _navigation_agent.get_next_path_position()
	var offset := next_point - global_position
	offset.y = 0.0
	if offset.length_squared() < 0.0001:
		return false
	steer_toward(offset.normalized() * speed, delta)
	return true


func face_point(point: Vector3, delta: float) -> void:
	var offset := point - global_position
	offset.y = 0.0
	if offset.length_squared() < 0.0001:
		return
	var target_yaw := atan2(-offset.x, -offset.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))


func _update_facing(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed < 0.1:
		return
	var target_yaw := atan2(-velocity.x, -velocity.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))


func _update_vision_cone_visibility() -> void:
	if _vision_cone_mesh != null:
		_vision_cone_mesh.visible = show_vision_cone_runtime


func _is_navigation_map_ready() -> bool:
	if _navigation_agent == null:
		return false
	return NavigationServer3D.map_get_iteration_id(_navigation_agent.get_navigation_map()) > 0


## === CALLBACKS ===

func _on_detection_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		trigger_suspicion(body.global_position)


## === API PÚBLICA ===

func trigger_suspicion(at_position: Vector3) -> void:
	last_known_position = at_position
	if state == AIState.PATROL or state == AIState.RETURNING:
		suspicion_timer = 3.0
		change_state(&"SUSPICION")


func trigger_alert(at_position: Vector3) -> void:
	last_known_position = at_position
	if state == AIState.PATROL or state == AIState.SUSPICION:
		change_state(&"ALERT")


func investigate_position(at_position: Vector3) -> void:
	trigger_alert(at_position)


func get_state_name() -> StringName:
	return StringName(AIState.keys()[state])


func is_combat_state() -> bool:
	return state == AIState.CHASE or state == AIState.SEARCHING


func can_see_position(point: Vector3) -> bool:
	return _is_in_vision_cone(point) and _has_clear_line(point)


func get_perception_level() -> float:
	return _perception_level


func set_navigation_target(target: Vector3) -> void:
	if _navigation_agent == null:
		return
	if _navigation_agent.target_position.distance_squared_to(target) < 0.01:
		return
	_navigation_agent.target_position = target


## Retorna Vector3.ZERO quando não há caminho disponível.
func get_next_path_point() -> Vector3:
	if not has_valid_path():
		return Vector3.ZERO
	return _navigation_agent.get_next_path_position()


func has_valid_path() -> bool:
	return (
		_navigation_agent != null
		and _is_navigation_map_ready()
		and not _navigation_agent.is_navigation_finished()
	)
