extends Camera3D
## Câmera inclinada que segue o alvo com suavização (TAREFA 002).
##
## A cada frame a câmera redefine explicitamente sua posição global e o
## alvo de visão (`look_at`), o que garante uma base ortogonal em espaço
## global e a anula escalas/transformações herdadas incorretas dos pais —
## proteção direta contra a anomalia de transform da câmera anterior.
##
## Sem rotação livre por mouse nesta etapa. A `OverviewCamera` de
## Scenes/core/main.tscn permanece na árvore, porém inativa, para uso
## futuro como câmera especial em áreas específicas.

@export_group("Alvo")
## Nó a ser seguido. Se vazio, procura um CharacterBody3D irmão e, por
## último, usa o pai.
@export var target_path: NodePath

@export_group("Enquadramento")
## Distância da câmera até o ponto de mira (unidades).
@export_range(1.0, 50.0, 0.1) var distance: float = 7.0
## Inclinação da câmera acima do horizontal, em graus (0 = rasante, 90 = topo).
@export_range(0.0, 89.0, 0.5) var pitch_degrees: float = 35.0
## Rotação horizontal em volta do alvo, em graus.
@export var yaw_degrees: float = 0.0
## Ponto de mira acima da origem do alvo (unidades).
@export var aim_height: float = 0.9

@export_group("Suavização")
## Intensidade do acompanhamento suave (maior = mais rápido). 0 = instantâneo.
@export_range(0.0, 50.0, 0.5) var follow_sharpness: float = 12.0

var _target: Node3D


func _ready() -> void:
	_target = _resolve_target()
	# Câmera única ativa durante a execução normal (conflito resolvido com a
	# OverviewCamera, que permanece inativa — ver 05_DECISIONS.md).
	current = true
	_snap_to_target()


func _process(delta: float) -> void:
	if _target == null:
		_target = _resolve_target()
		if _target == null:
			return

	var aim: Vector3 = _target.global_position + Vector3(0.0, aim_height, 0.0)
	var desired: Vector3 = _compute_position(aim)

	if follow_sharpness <= 0.0:
		global_position = desired
	else:
		# Exponencial: mesma resposta visual em qualquer taxa de quadros.
		var weight: float = 1.0 - exp(-follow_sharpness * delta)
		global_position = global_position.lerp(desired, weight)

	look_at(aim, Vector3.UP)


func _resolve_target() -> Node3D:
	if not target_path.is_empty():
		var node: Node = get_node_or_null(target_path)
		if node is Node3D:
			return node

	var parent: Node = get_parent()
	if parent == null:
		return null

	var sibling_body: Node = parent.get_node_or_null("CharacterBody3D")
	if sibling_body is Node3D:
		return sibling_body
	return parent as Node3D


func _compute_position(aim: Vector3) -> Vector3:
	var pitch: float = deg_to_rad(pitch_degrees)
	var yaw: float = deg_to_rad(yaw_degrees)
	var offset: Vector3 = Vector3(0.0, sin(pitch), cos(pitch)) * distance
	offset = offset.rotated(Vector3.UP, yaw)
	return aim + offset


## Posiciona a câmera na posição final imediatamente (sem espera de suavização).
func _snap_to_target() -> void:
	if _target == null:
		return
	var aim: Vector3 = _target.global_position + Vector3(0.0, aim_height, 0.0)
	global_position = _compute_position(aim)
	look_at(aim, Vector3.UP)
