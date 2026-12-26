class_name MenuController
extends Control

## Controlador do menu principal.
## Gerencia navegação entre opções e transições.

signal menu_action(action: String)

@export var menu_title: String = "HERD"
@export var title_subtitle: String = "The Harvest"


func _ready() -> void:
	_setup_buttons()
	_update_continue_visibility()
	menu_action.connect(_on_menu_action)


func _setup_buttons() -> void:
	var start_button := get_node_or_null("%StartButton") as Button
	if start_button != null:
		start_button.pressed.connect(_on_start_pressed)
		start_button.grab_focus()
	var continue_button := get_node_or_null("%ContinueButton") as Button
	if continue_button != null:
		continue_button.pressed.connect(_on_continue_pressed)
	var settings_button := get_node_or_null("%SettingsButton") as Button
	if settings_button != null:
		settings_button.pressed.connect(_on_settings_pressed)
	var credits_button := get_node_or_null("%CreditsButton") as Button
	if credits_button != null:
		credits_button.pressed.connect(_on_credits_pressed)
	var exit_button := get_node_or_null("%ExitButton") as Button
	if exit_button != null:
		exit_button.pressed.connect(_on_exit_pressed)


func _update_continue_visibility() -> void:
	var continue_button := get_node_or_null("%ContinueButton") as Button
	if continue_button == null:
		return
	var game_manager := _get_game_manager()
	continue_button.visible = game_manager != null and game_manager.has_save_data()


func _get_game_manager() -> GameManager:
	return get_node_or_null("/root/_game_manager") as GameManager


func _on_menu_action(action: String) -> void:
	var game_manager := _get_game_manager()
	if game_manager == null:
		return
	match action:
		"start":
			game_manager.start_game()
		"continue":
			game_manager.load_game()


func _on_start_pressed() -> void:
	emit_signal("menu_action", "start")


func _on_continue_pressed() -> void:
	emit_signal("menu_action", "continue")


func _on_settings_pressed() -> void:
	emit_signal("menu_action", "settings")


func _on_credits_pressed() -> void:
	emit_signal("menu_action", "credits")


func _on_exit_pressed() -> void:
	get_tree().quit()
