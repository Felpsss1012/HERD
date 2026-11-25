extends CharacterBody3D
## Controlador do protagonista (TAREFA 002).
##
## Movimento em oito direções no plano horizontal, relativo à orientação
## horizontal da câmera ativa, com aceleração/desaceleração configuráveis.
## Todo o cálculo de movimento usa `delta`, portanto a velocidade não
## depende da taxa de quadros.
##
## Não implementa salto (apenas gravidade). Caminhada, corrida e furtividade
## não estão implementadas; quando chegarem, poderão ajustar `move_speed`
## por um multiplicador sem reescrever este controlador.

@export_group("Movimento")
## Velocidade máxima horizontal (unidades/s).
@export var move_speed: float = 4.0
## Aceleração ao iniciar o movimento (unidades/s²).
@export var acceleration: float = 16.0
## Desaceleração ao parar (unidades/s²).
@export var deceleration: float = 20.0
## Gravidade aplicada quando o corpo não está no chão (unidades/s²).
@export var gravity: float = 9.8

@export_group("Câmera")
## Quando verdadeiro, o movimento é relativo ao plano horizontal da câmera
## ativa. Quando falso, usa os eixos globais (X = direita, -Z = "frente").
@export var camera_relative_movement: bool = true

const ACTION_LEFT: StringName = &"move_left"
const ACTION_RIGHT: StringName = &"move_right"
const ACTION_UP: StringName = &"move_up"
const ACTION_DOWN: StringName = &"move_down"

## Limiar para considerar que existe direção de movimento (evita ruído).
const _MIN_DIRECTION_LENGTH_SQ: float = 0.0001


func _ready() -> void:
	_check_transform_integrity()


func _physics_process(delta: float) -> void:
	# Gravidade (sem salto: a velocidade vertical nunca é aumentada para cima).
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Input em oito direções; `Input.get_vector` já limita a magnitude a 1,
	# então o diagonal não é mais rápido que o reto.
	var input_dir: Vector2 = Input.get_vector(ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN)
	var direction: Vector3 = _resolve_movement_direction(input_dir)

	# Alvo de velocidade no plano horizontal (direção normalizada * velocidade).
	var target_velocity: Vector3 = direction * move_speed
	var rate: float = acceleration if direction.length_squared() > 0.0 else deceleration

	# move_toward com `rate * delta` mantém a resposta consistente entre
	# taxas de quadros diferentes.
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	move_and_slide()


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

	if forward.length_squared() < _MIN_DIRECTION_LENGTH_SQ \
			or right.length_squared() < _MIN_DIRECTION_LENGTH_SQ:
		return Vector3(input_dir.x, 0.0, input_dir.y).normalized()

	forward = forward.normalized()
	right = right.normalized()

	# input_dir.y é -1 ao pressionar "frente" (move_up), por isso o sinal.
	var direction: Vector3 = right * input_dir.x - forward * input_dir.y
	return direction.normalized()


## Proteção contra escalas herdadas incorretas na hierarquia do personagem.
## Apenas avisa: corrigir a árvore de cenas é responsabilidade da cena.
func _check_transform_integrity() -> void:
	var global_scale: Vector3 = global_transform.basis.get_scale()
	if absf(global_scale.x - 1.0) > 0.01 \
			or absf(global_scale.y - 1.0) > 0.01 \
			or absf(global_scale.z - 1.0) > 0.01:
		push_warning(
			"Player: escala global anômala detectada (%s). "
			% str(global_scale)
			+ "Verifique transformações dos nós pais em Scenes/Player.tscn."
		)
