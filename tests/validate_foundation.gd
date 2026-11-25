extends SceneTree
## TAREFA 001 — Validação automatizada da fundação do projeto HERD.
##
## Executar com:
##   godot --headless --path . -s res://tests/validate_foundation.gd
##
## Sai com código 0 quando todas as verificações passam e 1 caso contrário.

const MAIN_SCENE_PATH: String = "res://Scenes/core/main.tscn"

const REQUIRED_ACTIONS: Array[String] = [
	"move_left",
	"move_right",
	"move_up",
	"move_down",
	"interact",
]

const RESOURCES_TO_LOAD: Array[String] = [
	"res://Scenes/core/main.tscn",
	"res://Scenes/world_test.tscn",
	"res://Scenes/Player.tscn",
	"res://Scripts/player.gd",
	"res://icon.svg",
]

const REQUIRED_NODES: Array[String] = [
	"WorldTest/Sun",
	"WorldTest/WorldEnvironment",
	"WorldTest/Player",
	"WorldTest/StaticBody3D/chao",
	"ReferenceGeometry/StoneBlock",
	"ReferenceGeometry/SlatePillar",
	"ReferenceGeometry/ClaySlab",
	"ReferenceGeometry/MossMarker",
	"OverviewCamera",
]

var _failures: Array[String] = []


func _init() -> void:
	_run()


func _run() -> void:
	_check_main_scene_setting()
	_check_input_actions()
	_check_resources()
	# Aguarda um frame para que a árvore de cena fique pronta antes das checagens em runtime.
	await process_frame
	await _check_main_scene_runtime()
	_report()


func _ok(message: String) -> void:
	print("[OK]   ", message)


func _fail(message: String) -> void:
	_failures.append(message)
	print("[FAIL] ", message)


func _check_main_scene_setting() -> void:
	var configured: String = str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if configured.is_empty():
		_fail("application/run/main_scene não está definido.")
		return
	var packed: PackedScene = load(configured) as PackedScene
	if packed == null:
		_fail("Não foi possível carregar a cena principal configurada: " + configured)
		return
	if configured == MAIN_SCENE_PATH or configured.begins_with("uid://"):
		_ok("Cena principal configurada e carregável: " + configured)
	else:
		_fail("Cena principal aponta para destino inesperado: " + configured)


func _check_input_actions() -> void:
	for action_name in REQUIRED_ACTIONS:
		if not InputMap.has_action(action_name):
			_fail("Ação de input ausente: " + action_name)
		elif InputMap.action_get_events(action_name).is_empty():
			_fail("Ação de input sem eventos mapeados: " + action_name)
		else:
			_ok("Ação de input presente com eventos: " + action_name)
	# As ações built-in continuam disponíveis para a cena de teste atual.
	for builtin_name in ["ui_accept", "ui_cancel", "ui_left", "ui_right", "ui_up", "ui_down"]:
		if InputMap.has_action(builtin_name):
			_ok("Ação built-in disponível: " + builtin_name)
		else:
			_fail("Ação built-in ausente: " + builtin_name)


func _check_resources() -> void:
	for path in RESOURCES_TO_LOAD:
		var resource: Resource = load(path)
		if resource == null:
			_fail("Recurso não carregou: " + path)
		else:
			_ok("Recurso carregou: " + path)


func _check_main_scene_runtime() -> void:
	var main: Node = load(MAIN_SCENE_PATH).instantiate()
	if main == null:
		_fail("Não foi possível instanciar a cena principal.")
		return
	root.add_child(main)
	await process_frame

	for node_path in REQUIRED_NODES:
		if main.get_node_or_null(node_path) == null:
			_fail("Nó ausente na cena principal: " + node_path)
		else:
			_ok("Nó presente: " + node_path)

	# TAREFA 002: o conflito de câmeras foi resolvido explicitamente —
	# OverviewCamera permanece preservada porém INATIVA (reserva para áreas
	# especiais) e a câmera do Player (follow_camera.gd) passa a ser a
	# única ativa durante a execução normal.
	var overview: Camera3D = main.get_node_or_null("OverviewCamera") as Camera3D
	if overview == null:
		_fail("OverviewCamera não encontrada.")
	elif overview.current:
		_fail("OverviewCamera não deve estar ativa após a TAREFA 002 (conflito com a câmera do Player).")
	else:
		_ok("OverviewCamera preservada e inativa (reserva para áreas especiais).")

	var player_camera: Camera3D = main.get_node_or_null("WorldTest/Player/Camera3D") as Camera3D
	if player_camera == null:
		_fail("Câmera do Player não encontrada.")
	elif player_camera.current:
		_ok("Câmera do Player ativa (câmera única da execução normal).")
	else:
		_fail("Câmera do Player não está ativa após a TAREFA 002.")

	main.free()


func _report() -> void:
	print("")
	if _failures.is_empty():
		print("RESULTADO: APROVADO — todas as verificações da fundação passaram.")
		quit(0)
	else:
		print("RESULTADO: REPROVADO — ", _failures.size(), " falha(s):")
		for failure in _failures:
			print("  - ", failure)
		quit(1)
