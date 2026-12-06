extends StaticBody3D
## Cunha triangular estática usada como rampa de teste (007.2.2-B).
##
## A malha visual (ArrayMesh) e o colisor trimesh (ConcavePolygonShape3D) são
## derivados da MESMA lista de triângulos explícitos, em espaço local:
##   - borda inferior: y = 0, z = 0, x de 0 até `width`;
##   - borda superior: y = `rise`, z = -`base_length`.
##
## A ordem dos vértices segue a convenção de face frontal da Godot 4
## (sentido horário visto de fora), comprovada empiricamente: as normais
## apontam para fora e a face inclinada aponta para cima. Physics engine do
## projeto: Jolt; trimesh é de face única (backface_collision = false).

@export var base_length: float = 6.5
@export var rise: float = 3.0
@export var width: float = 3.0
@export var ramp_material: Material

var mesh_instance: MeshInstance3D
var collision_shape: CollisionShape3D
var triangles: PackedVector3Array = PackedVector3Array()


func _ready() -> void:
	rebuild()


## Reconstrói malha e colisor a partir dos mesmos vértices.
func rebuild() -> void:
	triangles = build_wedge_triangles(base_length, rise, width)
	_ensure_children()

	mesh_instance.mesh = build_wedge_mesh(triangles)
	mesh_instance.material_override = ramp_material

	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = false
	shape.set_faces(triangles)
	collision_shape.shape = shape


func _ensure_children() -> void:
	if mesh_instance == null:
		mesh_instance = get_node_or_null("Mesh") as MeshInstance3D
	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		add_child(mesh_instance)

	if collision_shape == null:
		collision_shape = get_node_or_null("Collision") as CollisionShape3D
	if collision_shape == null:
		collision_shape = CollisionShape3D.new()
		collision_shape.name = "Collision"
		add_child(collision_shape)


## Triângulos da cunha em espaço local, no winding de face frontal da Godot.
static func build_wedge_triangles(
	length: float, height: float, wedge_width: float
) -> PackedVector3Array:
	var a := Vector3(0.0, 0.0, 0.0)
	var b := Vector3(wedge_width, 0.0, 0.0)
	var c := Vector3(wedge_width, height, -length)
	var d := Vector3(0.0, height, -length)
	var e := Vector3(wedge_width, 0.0, -length)
	var f := Vector3(0.0, 0.0, -length)

	return PackedVector3Array(
		[
			# Superfície inclinada (normal para cima).
			a,
			c,
			b,
			a,
			d,
			c,
			# Fundo (normal para baixo; coincide com o piso).
			a,
			e,
			f,
			a,
			b,
			e,
			# Face traseira em z = -length (normal para -Z).
			e,
			d,
			f,
			e,
			c,
			d,
			# Lateral esquerda em x = 0 (normal para -X).
			a,
			f,
			d,
			# Lateral direita em x = width (normal para +X).
			b,
			c,
			e,
		]
	)


## Malha visual a partir da mesma lista de triângulos.
static func build_wedge_mesh(tris: PackedVector3Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for vertex in tris:
		st.add_vertex(vertex)
	st.generate_normals()
	return st.commit()
