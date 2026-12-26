extends GutTest
## Testes da cena principal (tela de início crua, somente textos e botões).

const MAIN_SCENE_PATH: String = "res://Scenes/core/main.tscn"

var _menu: Control
var _gm: GameManager


func before_each() -> void:
	_gm = get_node_or_null("/root/_game_manager") as GameManager
	_menu = (load(MAIN_SCENE_PATH) as PackedScene).instantiate() as Control
	add_child(_menu)
	await get_tree().process_frame


func after_each() -> void:
	if is_instance_valid(_menu):
		_menu.queue_free()
	_menu = null
	if _gm != null:
		_gm.change_state(GameManager.GameState.MENU)
	await get_tree().process_frame


func test_main_scene_is_configured_and_contains_only_text_and_buttons() -> void:
	assert_eq(
		ProjectSettings.get_setting("application/run/main_scene"),
		MAIN_SCENE_PATH,
		"run/main_scene aponta para a tela de início"
	)
	assert_true(_menu != null and _menu is MenuController, "cena principal usa MenuController")
	if _menu == null:
		return

	var counts: Dictionary = {}
	_collect_types(_menu, counts)
	assert_eq(counts.get("Button", 0), 5, "cinco botões")
	assert_eq(counts.get("Label", 0), 2, "título e subtítulo")
	assert_eq(counts.get("TextureRect", 0), 0, "sem imagens/assets")
	assert_eq(counts.get("ColorRect", 0), 0, "sem background")
	assert_eq(counts.size(), 5, "somente Control, CenterContainer, VBoxContainer, Label e Button")

	var title := _menu.get_node_or_null("Center/Menu/Title") as Label
	var subtitle := _menu.get_node_or_null("Center/Menu/Subtitle") as Label
	assert_eq(title.text if title != null else "", "HERD", "título")
	assert_eq(subtitle.text if subtitle != null else "", "The Harvest", "subtítulo")

	var expected: Dictionary = {
		"StartButton": "Iniciar",
		"ContinueButton": "Continuar",
		"SettingsButton": "Opções",
		"CreditsButton": "Créditos",
		"ExitButton": "Sair",
	}
	for node_name: String in expected.keys():
		var button := _menu.get_node_or_null("%" + node_name) as Button
		assert_not_null(button, "botão %s presente e único" % node_name)
		if button != null:
			assert_eq(button.text, expected[node_name], "texto de %s" % node_name)


func test_start_button_focuses_and_triggers_game_manager() -> void:
	if _menu == null or _gm == null:
		return

	var actions: Array[String] = []
	_menu.menu_action.connect(func(action: String) -> void: actions.append(action))

	var start_button := _menu.get_node_or_null("%StartButton") as Button
	assert_true(start_button.has_focus(), "foco inicial no botão Iniciar")

	_gm.change_state(GameManager.GameState.MENU)
	start_button.pressed.emit()
	assert_eq(actions, ["start"], "sinal menu_action start emitido")
	assert_eq(_gm.current_state, GameManager.GameState.TRANSITION, "Iniciar chama GameManager.start_game()")


func test_continue_visibility_and_menu_actions() -> void:
	if _menu == null or _gm == null:
		return

	var actions: Array[String] = []
	_menu.menu_action.connect(func(action: String) -> void: actions.append(action))

	var continue_button := _menu.get_node_or_null("%ContinueButton") as Button
	assert_eq(continue_button.visible, _gm.has_save_data(), "Continuar segue o save do GameManager")

	continue_button.pressed.emit()
	(_menu.get_node_or_null("%SettingsButton") as Button).pressed.emit()
	(_menu.get_node_or_null("%CreditsButton") as Button).pressed.emit()
	assert_eq(actions, ["continue", "settings", "credits"], "sinais dos botões")


func _collect_types(node: Node, counts: Dictionary) -> void:
	var type_name := node.get_class()
	counts[type_name] = int(counts.get(type_name, 0)) + 1
	for child in node.get_children():
		_collect_types(child, counts)
