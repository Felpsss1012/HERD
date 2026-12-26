class_name Player
extends CharacterBody3D
## Controlador do protagonista (TAREFA 003 / LOC-002).
##
## Movimento em oito direções no plano horizontal, relativo à orientação
## horizontal da câmera ativa, com aceleração/desaceleração configuráveis.
## Estados de locomoção: IDLE, WALK, RUN, CROUCH, DODGE.
## Todo o cálculo de movimento usa `delta`, portanto a velocidade não
## depende da taxa de quadros.
##
## Não implementa salto (apenas gravidade). Furtividade e combate são
## sistemas futuros; este controlador expõe multiplicadores de velocidade
## e sinais de estado para integração posterior.

## Emitido quando o estado de movimento muda.
signal movement_state_changed(old_state: StringName, new_state: StringName)

## Estados de movimento do protagonista.
enum MovementState { IDLE, WALK, RUN, CROUCH, DODGE }

const ACTION_LEFT: StringName = &"move_left"
const ACTION_RIGHT: StringName = &"move_right"
const ACTION_UP: StringName = &"move_up"
const ACTION_DOWN: StringName = &"move_down"
const ACTION_SPRINT: StringName = &"sprint"
const ACTION_CROUCH: StringName = &"crouch"
const ACTION_DODGE: StringName = &"dodge"

## Limiar para considerar que existe direção de movimento (evita ruído).
const _MIN_DIRECTION_LENGTH_SQ: float = 0.0001

@export_group("Movimento")
## Velocidade máxima horizontal base (unidades/s) — caminhada.
@export var move_speed: float = 4.0
## Aceleração ao iniciar o movimento (unidades/s²).
@export var acceleration: float = 16.0
## Desaceleração ao parar (unidades/s²).
@export var deceleration: float = 20.0
## Gravidade aplicada quando o corpo não está no chão (unidades/s²).
@export var gravity: float = 9.8

@export_group("Corrida")
## Multiplicador de velocidade ao correr (Shift).
@export var run_speed_multiplier: float = 1.7
## Aceleração específica para corrida (unidades/s²); 0 = usa `acceleration`.
@export var run_acceleration: float = 0.0

@export_group("Agachamento")
## Multiplicador de velocidade ao agachar (Ctrl).
@export var crouch_speed_multiplier: float = 0.5
## Aceleração específica para agachamento (unidades/s²); 0 = usa `acceleration`.
@export var crouch_acceleration: float = 0.0
## Altura do colisor em pé (metros/unidades). Deve corresponder à cena.
@export var standing_collider_height: float = 1.2
## Altura do colisor agachado (metros/unidades). LOC-002 decisão A=0.9m.
@export var crouch_collider_height: float = 0.9
## Largura/profundidade do colisor (metros/unidades).
@export var collider_width: float = 0.6
## Profundidade do colisor (metros/unidades).
@export var collider_depth: float = 0.6

@export_group("Esquiva / Rolamento")
## Distância do deslocamento da esquiva (unidades).
@export var dodge_distance: float = 3.0
## Duração da esquiva (segundos).
@export var dodge_duration: float = 0.35
## Tempo de recuperação após a esquiva (segundos) — input de movimento ignorado.
@export var dodge_recovery_time: float = 0.2
## Cooldown após o término da fase ativa da esquiva (segundos). Inclui o
## período de recuperação existente; não é somado a ele.
@export var dodge_cooldown: float = 1.5
## Aceleração aplicada durante a esquiva (unidades/s²); 0 = instantânea para a velocidade alvo.
@export var dodge_acceleration: float = 100.0

@export_group("Câmera")
## Quando verdadeiro, o movimento é relativo ao plano horizontal da câmera
## ativa. Quando falso, usa os eixos globais (X = direita, -Z = "frente").
@export var camera_relative_movement: bool = true

@export_group("Saúde")
## Pontos de vida do protagonista.
@export var health: int = 100

## Estado atual de movimento.
var movement_state: MovementState = MovementState.IDLE

## Direção do último movimento válido (para esquiva sem input).
var _last_valid_direction: Vector3 = Vector3.ZERO

## Tempo restante de esquiva (segundos).
var _dodge_timer: float = 0.0

## Tempo restante de recuperação após esquiva (segundos).
var _dodge_recovery_timer: float = 0.0

## Tempo restante de cooldown da esquiva (segundos).
var _dodge_cooldown_timer: float = 0.0

## Velocidade alvo durante a esquiva (unidades/s).
var _dodge_target_speed: float = 0.0

## Direção da esquiva atual (normalizada).
var _dodge_direction: Vector3 = Vector3.ZERO

## Indica se o jogador está segurando o botão de corrida.
var _sprint_held: bool = false

## Indica se o jogador está segurando o botão de agachamento.
var _crouch_held: bool = false

## Postura física (LOC-002). Separada do estado lógico (decisão H).
var _is_physically_crouched: bool = false
var _is_forced_crouched: bool = false

var _standing_shape: BoxShape3D
var _crouch_shape: BoxShape3D
var _standing_shape_position: Vector3 = Vector3.ZERO
var _crouch_shape_position: Vector3 = Vector3.ZERO
var _headroom_shape: BoxShape3D
var _headroom_query: PhysicsShapeQueryParameters3D
## Resultado reutilizado da sonda de espaço (API non-allocating do Godot 4.8).
var _headroom_result: PhysicsIntersectShapeResult3D

@onready var _collision_shape: CollisionShape3D = $CollisionShape3D


func _enter_tree() -> void:
	add_to_group("player")

func _ready() -> void:
	_check_transform_integrity()
	_setup_crouch_shapes()


func _setup_crouch_shapes() -> void:
	# Mantém o nó CollisionShape3D e a escala unitária; troca apenas o recurso
	# de forma e a posição local para ancorar os pés (decisões A/B).
	if _collision_shape == null:
		push_warning("Player: CollisionShape3D não encontrado; agachamento físico desativado.")
		return

	var current_shape := _collision_shape.shape as BoxShape3D
	if current_shape != null:
		standing_collider_height = current_shape.size.y
		collider_width = current_shape.size.x
		collider_depth = current_shape.size.z
		_standing_shape_position = _collision_shape.position

	# Recursos independentes por instância (não mutar shape compartilhado).
	_standing_shape = BoxShape3D.new()
	_standing_shape.size = Vector3(collider_width, standing_collider_height, collider_depth)
	_crouch_shape = BoxShape3D.new()
	_crouch_shape.size = Vector3(collider_width, crouch_collider_height, collider_depth)

	# Ancora os pés: bottom local = position.y - height/2 deve permanecer constante.
	var standing_bottom := _standing_shape_position.y - (standing_collider_height / 2.0)
	_crouch_shape_position = Vector3(
		_standing_shape_position.x,
		standing_bottom + (crouch_collider_height / 2.0),
		_standing_shape_position.z
	)

	# Garante estado inicial em pé com recurso próprio da instância.
	_collision_shape.shape = _standing_shape
	_collision_shape.position = _standing_shape_position
	_is_physically_crouched = false
	_is_forced_crouched = false

	# Sonda de espaço para levantamento (delta acima da postura agachada).
	_headroom_shape = BoxShape3D.new()
	_update_headroom_shape()
	_headroom_query = PhysicsShapeQueryParameters3D.new()
	_headroom_query.shape = _headroom_shape
	_headroom_query.collide_with_bodies = true
	_headroom_query.collide_with_areas = false
	_headroom_query.exclude = [get_rid()]
	_headroom_result = PhysicsIntersectShapeResult3D.new()
	_headroom_result.max_intersections = 1


func _update_headroom_shape() -> void:
	if _headroom_shape == null:
		return
	var check_height := maxf(standing_collider_height - crouch_collider_height, 0.01)
	# Margem pequena para evitar falso negativo por contato numérico no topo.
	_headroom_shape.size = Vector3(
		maxf(collider_width - 0.02, 0.01), check_height, maxf(collider_depth - 0.02, 0.01)
	)


func _physics_process(delta: float) -> void:
	# Gravidade (sem salto: a velocidade vertical nunca é aumentada para cima).
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Atualiza timers de esquiva.
	# O cooldown começa exatamente quando a fase ativa termina e já engloba
	# a recuperação existente (não é somado a ela). Por isso a contagem do
	# cooldown não avança no mesmo passo em que ele é iniciado.
	var cooldown_started: bool = false
	if _dodge_timer > 0.0:
		_dodge_timer -= delta
		if _dodge_timer <= 0.0:
			_dodge_cooldown_timer = maxf(dodge_cooldown, 0.0)
			cooldown_started = true
	if _dodge_recovery_timer > 0.0:
		_dodge_recovery_timer -= delta
	if _dodge_cooldown_timer > 0.0 and not cooldown_started:
		_dodge_cooldown_timer = maxf(_dodge_cooldown_timer - delta, 0.0)

	# Input de ações de locomoção.
	_sprint_held = Input.is_action_pressed(ACTION_SPRINT)
	_crouch_held = Input.is_action_pressed(ACTION_CROUCH)

	# Atualiza postura física (LOC-002, decisões A-H).
	_update_physical_posture()

	# Verifica input de esquiva (apenas se estiver disponível).
	var dodge_pressed: bool = Input.is_action_just_pressed(ACTION_DODGE)
	if dodge_pressed and can_dodge():
		_start_dodge()

	# Se estiver em esquiva, processa movimento de esquiva e retorna.
	if _dodge_timer > 0.0:
		_process_dodge(delta)
		move_and_slide()
		return

	# Durante recuperação, ignora input de movimento mas permite gravidade/deslizamento.
	if _dodge_recovery_timer > 0.0:
		# Aplica desaceleração suave durante recuperação.
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
		move_and_slide()
		return

	# Movimento normal (caminhada, corrida, agachamento).
	_process_normal_movement(delta)
	move_and_slide()


func _process_normal_movement(delta: float) -> void:
	# Input em oito direções; `Input.get_vector` já limita a magnitude a 1,
	# então o diagonal não é mais rápido que o reto.
	var input_dir: Vector2 = Input.get_vector(ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN)
	var direction: Vector3 = _resolve_movement_direction(input_dir)

	# Guarda última direção válida para esquiva sem input.
	if direction.length_squared() > _MIN_DIRECTION_LENGTH_SQ:
		_last_valid_direction = direction

	# Determina o estado de movimento desejado baseado no input.
	var desired_state: MovementState = _determine_movement_state(direction)

	# Aplica transição de estado.
	_set_movement_state(desired_state)

	# Calcula velocidade alvo baseada no estado atual.
	var current_max_speed: float = _get_current_max_speed()
	var current_acceleration: float = _get_current_acceleration()

	var target_velocity: Vector3 = direction * current_max_speed
	var rate: float = current_acceleration if direction.length_squared() > 0.0 else deceleration

	# move_toward com `rate * delta` mantém a resposta consistente entre
	# taxas de quadros diferentes.
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)


func _determine_movement_state(direction: Vector3) -> MovementState:
	# Prioridade: esquiva (já tratada) > agachamento > corrida > caminhada > idle.
	# Agachamento e corrida são mutuamente exclusivos; agachamento tem prioridade.
	# H: em movimento forçado agachado, resolve como CROUCH (velocidade/animação coerentes).
	var has_movement: bool = direction.length_squared() > _MIN_DIRECTION_LENGTH_SQ

	if not has_movement:
		return MovementState.IDLE

	if _crouch_held or _is_physically_crouched:
		return MovementState.CROUCH

	if _sprint_held:
		return MovementState.RUN

	return MovementState.WALK


func _get_current_max_speed() -> float:
	match movement_state:
		MovementState.WALK:
			return move_speed
		MovementState.RUN:
			return move_speed * run_speed_multiplier
		MovementState.CROUCH:
			return move_speed * crouch_speed_multiplier
		MovementState.DODGE:
			return _dodge_target_speed
		_:
			return 0.0


## Indica se uma nova esquiva pode ser iniciada agora. LOC-001: exige contato
## válido com o chão no momento da tentativa, além do fim da fase ativa,
## da recuperação e do cooldown.
func can_dodge() -> bool:
	return (
		is_on_floor()
		and _dodge_timer <= 0.0
		and _dodge_recovery_timer <= 0.0
		and _dodge_cooldown_timer <= 0.0
	)


## Tempo restante do cooldown da esquiva (segundos).
func get_dodge_cooldown_remaining() -> float:
	return maxf(_dodge_cooldown_timer, 0.0)


## Velocidade horizontal alvo do estado atual (unidades/s), apenas leitura.
func get_target_horizontal_speed() -> float:
	if _dodge_timer > 0.0:
		return _dodge_target_speed
	if _dodge_recovery_timer > 0.0:
		return 0.0
	if movement_state == MovementState.IDLE:
		return 0.0
	return _get_current_max_speed()


func _get_current_acceleration() -> float:
	match movement_state:
		MovementState.RUN:
			return run_acceleration if run_acceleration > 0.0 else acceleration
		MovementState.CROUCH:
			return crouch_acceleration if crouch_acceleration > 0.0 else acceleration
		_:
			return acceleration


func _set_movement_state(new_state: MovementState) -> void:
	if new_state != movement_state:
		var old_state: MovementState = movement_state
		movement_state = new_state
		movement_state_changed.emit(
			_state_to_string_name(old_state), _state_to_string_name(new_state)
		)


func _state_to_string_name(state: MovementState) -> StringName:
	match state:
		MovementState.IDLE:
			return &"IDLE"
		MovementState.WALK:
			return &"WALK"
		MovementState.RUN:
			return &"RUN"
		MovementState.CROUCH:
			return &"CROUCH"
		MovementState.DODGE:
			return &"DODGE"
		_:
			return &"IDLE"


func _start_dodge() -> void:
	# Determina direção da esquiva: input atual ou última direção válida.
	var input_dir: Vector2 = Input.get_vector(ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN)
	var direction: Vector3 = _resolve_movement_direction(input_dir)

	if direction.length_squared() < _MIN_DIRECTION_LENGTH_SQ:
		direction = _last_valid_direction

	if direction.length_squared() < _MIN_DIRECTION_LENGTH_SQ:
		# Sem direção válida: não inicia esquiva.
		return

	_dodge_direction = direction.normalized()
	_dodge_timer = dodge_duration
	_dodge_recovery_timer = dodge_duration + dodge_recovery_time

	# Calcula velocidade alvo para percorrer `dodge_distance` em `dodge_duration`.
	_dodge_target_speed = dodge_distance / dodge_duration if dodge_duration > 0.0 else 0.0

	_set_movement_state(MovementState.DODGE)


func _process_dodge(delta: float) -> void:
	# Acelera rapidamente até a velocidade alvo da esquiva.
	var rate: float = dodge_acceleration if dodge_acceleration > 0.0 else _dodge_target_speed * 10.0
	var target_velocity: Vector3 = _dodge_direction * _dodge_target_speed

	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	# O timer de esquiva é decrementado em _physics_process.
	# Quando chegar a zero, o estado volta para IDLE/WALK/etc no próximo frame.


## Converte o input 2D em direção horizontal 3D (normalizada), relativa
## à câmera quando ela estiver disponível.
func _resolve_movement_direction(input_dir: Vector2) -> Vector3:
	if input_dir.length_squared() < _MIN_DIRECTION_LENGTH_SQ:
		return Vector3.ZERO

	var camera: Camera3D = get_viewport().get_camera_3d() if camera_relative_movement else null
	if camera == null:
		# Fallback sem câmera: -Z é a "frente" (mesma convenção da câmera padrão).
		return Vector3(input_dir.x, 0.0, input_dir.y).normalized()

	# Projeção da orientação da câmera no plano horizontal (descarta o pitch).
	var camera_basis: Basis = camera.global_transform.basis
	var forward: Vector3 = -camera_basis.z
	forward.y = 0.0
	var right: Vector3 = camera_basis.x
	right.y = 0.0

	if (
		forward.length_squared() < _MIN_DIRECTION_LENGTH_SQ
		or right.length_squared() < _MIN_DIRECTION_LENGTH_SQ
	):
		return Vector3(input_dir.x, 0.0, input_dir.y).normalized()

	forward = forward.normalized()
	right = right.normalized()

	# input_dir.y é -1 ao pressionar "frente" (move_up), por isso o sinal.
	var direction: Vector3 = right * input_dir.x - forward * input_dir.y
	return direction.normalized()


## LOC-002: indica se a postura física atual está agachada.
func is_physically_crouched() -> bool:
	return _is_physically_crouched


## LOC-002: indica se o personagem está agachado por falta de espaço (C/D).
func is_forced_crouched() -> bool:
	return _is_forced_crouched


## LOC-002: altura atual do colisor físico.
func get_collider_height() -> float:
	if _collision_shape != null and _collision_shape.shape is BoxShape3D:
		return (_collision_shape.shape as BoxShape3D).size.y
	return standing_collider_height


func _update_physical_posture() -> void:
	if _collision_shape == null or _standing_shape == null or _crouch_shape == null:
		return

	# G: manter postura física no ar. F: manter durante esquiva ativa/recuperação.
	var can_change_posture := is_on_floor() and _dodge_timer <= 0.0 and _dodge_recovery_timer <= 0.0
	if not can_change_posture:
		return

	if _crouch_held:
		_apply_crouch_posture(false)
		return

	# C/D: só levanta se houver espaço; sem espaço permanece agachado (forçado).
	if _has_stand_clearance():
		_apply_standing_posture()
	else:
		_apply_crouch_posture(true)


func _apply_crouch_posture(forced: bool) -> void:
	_is_physically_crouched = true
	_is_forced_crouched = forced and not _crouch_held
	if _collision_shape.shape != _crouch_shape:
		_collision_shape.position = _crouch_shape_position
		_collision_shape.shape = _crouch_shape
	elif _collision_shape.position != _crouch_shape_position:
		_collision_shape.position = _crouch_shape_position


func _apply_standing_posture() -> void:
	_is_physically_crouched = false
	_is_forced_crouched = false
	if _collision_shape.shape != _standing_shape:
		_collision_shape.position = _standing_shape_position
		_collision_shape.shape = _standing_shape
	elif _collision_shape.position != _standing_shape_position:
		_collision_shape.position = _standing_shape_position


func _has_stand_clearance() -> bool:
	if not _is_physically_crouched:
		return true
	if _headroom_shape == null or _headroom_query == null or _headroom_result == null:
		return true
	var space_state := get_world_3d().direct_space_state
	if space_state == null:
		return true

	_update_headroom_shape()
	var check_height := _headroom_shape.size.y
	# Centro da sonda: topo do colisor agachado + metade da altura de checagem.
	var crouch_top_local := _crouch_shape_position.y + (crouch_collider_height / 2.0)
	var local_center := Vector3(
		_standing_shape_position.x,
		crouch_top_local + (check_height / 2.0),
		_standing_shape_position.z
	)
	_headroom_query.transform = global_transform * Transform3D(Basis.IDENTITY, local_center)
	# margin pequena ajuda estabilidade numérica.
	_headroom_query.margin = 0.001
	# GODOT 4.8: consulta non-allocating (resultado reutilizado; sem Array/Dictionary por passo).
	var blocked := space_state.intersect_shape_into(_headroom_query, _headroom_result)
	return not blocked


## Proteção contra escalas herdadas incorretas na hierarquia do personagem.
## Apenas avisa: corrigir a árvore de cenas é responsabilidade da cena.
func _check_transform_integrity() -> void:
	var global_scale: Vector3 = global_transform.basis.get_scale()
	if (
		absf(global_scale.x - 1.0) > 0.01
		or absf(global_scale.y - 1.0) > 0.01
		or absf(global_scale.z - 1.0) > 0.01
	):
		push_warning(
			(
				"Player: escala global anômala detectada (%s). " % str(global_scale)
				+ "Verifique transformações dos nós pais em Scenes/Player.tscn."
			)
		)
