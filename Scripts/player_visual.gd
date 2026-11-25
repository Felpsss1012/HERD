extends AnimatedSprite3D
## Apresentação visual do protagonista (TAREFA 002).
##
## Separa a lógica de movimento (Scripts/player.gd) da escolha do sprite:
## apenas lê a velocidade do corpo pai e a orientação relativa à câmera
## ativa para escolher uma das quatro direções visuais:
##
##   - frente  → animação "down-idle"  (movimento em direção à câmera)
##   - costas  → animação "up-idle"    (movimento para longe da câmera)
##   - direita → animação "right-idle"
##   - esquerda→ animação "right-idle" com `flip_h` (sem spritesheet próprio)
##
## As direções são calculadas no espaço da câmera (movimento relativo à
## câmera), não a partir da posição absoluta da câmera.
##
## Nota: os spritesheets diagonais ("down-right-idle", "up-right-idle")
## existem em Assets/player/ e podem ser usados futuramente para refinar
## as diagonais; nesta etapa vale a regra de quatro direções com eixo
## dominante. Nenhuma arte foi substituída.

@export_group("Apresentação")
## Velocidade mínima (unidades/s) para considerar que há mudança de direção.
@export var facing_min_speed: float = 0.05

const ANIMATION_DOWN: StringName = &"down-idle"
const ANIMATION_UP: StringName = &"up-idle"
const ANIMATION_RIGHT: StringName = &"right-idle"

const _MIN_CAMERA_AXIS_LENGTH_SQ: float = 0.0001

@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D


func _process(_delta: float) -> void:
	if _body == null:
		return

	var horizontal_velocity: Vector3 = Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	if horizontal_velocity.length_squared() < facing_min_speed * facing_min_speed:
		# Parado: mantém a última direção (idle continua na animação atual).
		return

	_apply_facing(_to_camera_space(horizontal_velocity))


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


## Escolhe a direção visual usando o eixo dominante (quatro direções).
func _apply_facing(facing: Vector2) -> void:
	if absf(facing.x) >= absf(facing.y):
		# Lateral dominante: esquerda é o sprite da direita espelhado.
		_set_facing(ANIMATION_RIGHT, facing.x < 0.0)
	elif facing.y > 0.0:
		_set_facing(ANIMATION_UP, false)
	else:
		_set_facing(ANIMATION_DOWN, false)


func _set_facing(anim: StringName, flip: bool) -> void:
	flip_h = flip
	if animation != anim or not is_playing():
		play(anim)
