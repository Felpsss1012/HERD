extends AnimatedSprite3D
## Apresentação visual do protagonista (PROMPT 003.1).
##
## Separa a lógica de movimento (Scripts/player.gd) da escolha do sprite:
## apenas lê a velocidade do corpo pai e a orientação relativa à câmera
## ativa para escolher uma das oito direções visuais:
##
##   - down       → "down-idle"
##   - down-right → "down-right-idle"
##   - right      → "right-idle"
##   - up-right   → "up-right-idle"
##   - up         → "up-idle"
##   - down-left  → "down-right-idle" com `flip_h`
##   - left       → "right-idle" com `flip_h`
##   - up-left    → "up-right-idle" com `flip_h`
##
## Os sprites das três direções esquerdas não existem como recurso próprio e
## são obtidos espelhando horizontalmente os sprites da direita.
##
## Estados de movimento suportados: IDLE, WALK, RUN, CROUCH, DODGE.
## Para cada direção de sprite, tenta usar uma animação específica (ex.:
## "down-walk", "down-right-run"). Se não existir, cai para a animação base
## da direção ("down-idle", "down-right-idle"). Isso permite arte provisória
## sem quebrar a estrutura.
##
## As direções são calculadas no espaço da câmera (movimento relativo à
## câmera), não a partir da posição absoluta da câmera.
##
## A direção visual é armazenada explicitamente (`_facing_direction` /
## `_facing_sprite_direction` / `_facing_flip`) e não é deduzida do nome da
## animação em reprodução. Assim, a orientação é preservada ao trocar uma
## animação de locomoção por uma idle, mesmo quando existirem animações
## específicas por estado. Os nomes seguem o padrão "<direção>-<estado>"
## ("right-run") e "<direção>-idle" ("right-idle").
##
## Estabilidade: a direção é escolhida por setores angulares de 45° com
## histerese. Comparações de eixo dominante com empate exato em 45° eram
## instáveis: a projeção da velocidade variava o suficiente entre o passo de
## física e o quadro de renderização para alternar entre duas animações
## cardinais a cada frame em movimentos diagonais.

@export_group("Apresentação")
## Velocidade mínima (unidades/s) para considerar que há mudança de direção.
@export var facing_min_speed: float = 0.05
## Histerese angular (graus) antes de trocar de setor visual. Evita
## alternâncias involuntárias quando a direção fica próxima de uma fronteira.
@export_range(0.0, 20.0, 0.5) var facing_hysteresis_degrees: float = 5.0

const DIRECTION_DOWN: StringName = &"down"
const DIRECTION_DOWN_RIGHT: StringName = &"down-right"
const DIRECTION_RIGHT: StringName = &"right"
const DIRECTION_UP_RIGHT: StringName = &"up-right"
const DIRECTION_UP: StringName = &"up"
const DIRECTION_UP_LEFT: StringName = &"up-left"
const DIRECTION_LEFT: StringName = &"left"
const DIRECTION_DOWN_LEFT: StringName = &"down-left"

## Sufixo da animação base (idle) de cada direção.
const IDLE_SUFFIX: String = "-idle"

## Meia largura de um setor angular (8 setores de 45°).
const _SECTOR_HALF_ANGLE_DEG: float = 22.5
## Separação entre os centros dos setores.
const _SECTOR_STEP_DEG: float = 45.0

const _MIN_CAMERA_AXIS_LENGTH_SQ: float = 0.0001
const _MIN_FACING_LENGTH_SQ: float = 0.000001

@onready var _body: Player = get_parent() as Player

## Direção visual lógica atual (ex.: "down", "up-right", "left").
var _facing_direction: StringName = DIRECTION_DOWN
## Direção do spritesheet usado (esquerda usa o sprite da direita).
var _facing_sprite_direction: StringName = DIRECTION_DOWN
## Espelhamento lateral atual da direção visual.
var _facing_flip: bool = false


func _ready() -> void:
	# Conecta ao sinal de mudança de estado para reagir imediatamente.
	if _body and _body.has_signal("movement_state_changed"):
		_body.movement_state_changed.connect(_on_movement_state_changed)


func _process(_delta: float) -> void:
	if _body == null:
		return

	var horizontal_velocity: Vector3 = Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	if horizontal_velocity.length_squared() < facing_min_speed * facing_min_speed:
		# Parado: mantém a última direção (idle continua na animação atual).
		return

	_apply_facing(_to_camera_space(horizontal_velocity))


func _on_movement_state_changed(old_state: StringName, new_state: StringName) -> void:
	# Força atualização imediata da animação quando o estado muda.
	# O _process fará a atualização no próximo frame, mas isso garante
	# que a transição visual comece sem esperar.
	if _body == null:
		return

	var horizontal_velocity: Vector3 = Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	if horizontal_velocity.length_squared() >= facing_min_speed * facing_min_speed:
		_apply_facing(_to_camera_space(horizontal_velocity))
	else:
		# Parado: apenas atualiza para a animação idle da direção atual.
		_update_animation_for_state(StringName(new_state))


## Projeta uma direção do mundo no plano horizontal da câmera.
## Retorna (x = direita na tela, y = para longe da câmera / costas).
func _to_camera_space(world_direction: Vector3) -> Vector2:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return Vector2(world_direction.x, world_direction.z)

	var camera_basis: Basis = camera.global_transform.basis
	var forward: Vector3 = -camera_basis.z
	forward.y = 0.0
	var right: Vector3 = camera_basis.x
	right.y = 0.0

	if forward.length_squared() < _MIN_CAMERA_AXIS_LENGTH_SQ \
			or right.length_squared() < _MIN_CAMERA_AXIS_LENGTH_SQ:
		return Vector2(world_direction.x, world_direction.z)

	forward = forward.normalized()
	right = right.normalized()
	return Vector2(world_direction.dot(right), world_direction.dot(forward))


## Escolhe a direção visual em oito setores angulares, com histerese para
## permanecer no setor atual enquanto a direção não se afastar o suficiente.
func _apply_facing(facing: Vector2) -> void:
	if facing.length_squared() < _MIN_FACING_LENGTH_SQ:
		return

	var direction: StringName = _select_direction(facing)
	if direction == _facing_direction:
		# Sem mudança efetiva: não reinicia a animação em reprodução.
		return

	_set_facing(direction)


## Converte o vetor (x = direita, y = frente) em uma das oito direções.
## Ângulo 0° = "up"; 90° = "right"; ±180° = "down".
func _select_direction(facing: Vector2) -> StringName:
	var angle: float = rad_to_deg(atan2(facing.x, facing.y))
	var hysteresis: float = clampf(
		facing_hysteresis_degrees,
		0.0,
		_SECTOR_HALF_ANGLE_DEG
	)
	var threshold: float = _SECTOR_HALF_ANGLE_DEG + hysteresis
	if absf(_angle_difference(angle, _direction_center_angle(_facing_direction))) <= threshold:
		return _facing_direction

	return _direction_for_angle(angle)


## Direção nominal do setor que contém o ângulo informado.
func _direction_for_angle(angle: float) -> StringName:
	var sector: int = int(round(angle / _SECTOR_STEP_DEG))
	match sector:
		1:
			return DIRECTION_UP_RIGHT
		2:
			return DIRECTION_RIGHT
		3:
			return DIRECTION_DOWN_RIGHT
		4, -4:
			return DIRECTION_DOWN
		-3:
			return DIRECTION_DOWN_LEFT
		-2:
			return DIRECTION_LEFT
		-1:
			return DIRECTION_UP_LEFT
		_:
			return DIRECTION_UP


## Ângulo central (graus) de uma direção lógica.
func _direction_center_angle(direction: StringName) -> float:
	match direction:
		DIRECTION_UP_RIGHT:
			return 45.0
		DIRECTION_RIGHT:
			return 90.0
		DIRECTION_DOWN_RIGHT:
			return 135.0
		DIRECTION_DOWN:
			return 180.0
		DIRECTION_DOWN_LEFT:
			return -135.0
		DIRECTION_LEFT:
			return -90.0
		DIRECTION_UP_LEFT:
			return -45.0
		_:
			return 0.0


## Diferença angular assinada no intervalo (-180, 180].
func _angle_difference(a: float, b: float) -> float:
	return fposmod(a - b + 180.0, 360.0) - 180.0


## Aplica a direção lógica, derivando sprite e espelhamento.
func _set_facing(direction: StringName) -> void:
	_facing_direction = direction

	var sprite_direction: StringName = direction
	var flip: bool = false
	match direction:
		DIRECTION_DOWN_LEFT:
			sprite_direction = DIRECTION_DOWN_RIGHT
			flip = true
		DIRECTION_LEFT:
			sprite_direction = DIRECTION_RIGHT
			flip = true
		DIRECTION_UP_LEFT:
			sprite_direction = DIRECTION_UP_RIGHT
			flip = true

	_facing_sprite_direction = sprite_direction
	_facing_flip = flip
	flip_h = _facing_flip
	_play_directional_animation()


## Reproduz a animação da direção armazenada, aplicando o sufixo do estado
## atual quando a animação específica existir. Caso contrário, usa a idle.
func _play_directional_animation() -> void:
	if _body == null or sprite_frames == null:
		return

	var state_suffix: String = _state_animation_suffix(_body.movement_state)
	var target_anim: StringName = StringName(String(_facing_sprite_direction) + IDLE_SUFFIX)
	if not state_suffix.is_empty():
		var candidate: StringName = StringName(String(_facing_sprite_direction) + state_suffix)
		if sprite_frames.has_animation(candidate):
			target_anim = candidate

	if animation != target_anim or not is_playing():
		play(target_anim)


## Sufixo de animação correspondente ao estado tipado do controlador.
func _state_animation_suffix(state: Player.MovementState) -> String:
	match state:
		Player.MovementState.WALK:
			return "-walk"
		Player.MovementState.RUN:
			return "-run"
		Player.MovementState.CROUCH:
			return "-crouch"
		Player.MovementState.DODGE:
			return "-dodge"
		_:
			return ""


func _update_animation_for_state(_state_name: StringName) -> void:
	# Atualiza a animação para o estado atual mantendo a direção armazenada.
	_play_directional_animation()


## Direção visual lógica atual (útil para diagnóstico e testes).
func get_facing_direction() -> StringName:
	return _facing_direction
