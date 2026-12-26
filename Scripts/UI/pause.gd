class_name PauseController
extends Control

## Controlador do menu de pausa.
## Gerencia pausa, salvamento e transições.

signal pause_requested()
signal menu_action(action: String)

func _ready() -> void:
	_setup_buttons()

func _setup_buttons() -> void:
	if has_node("ResumeButton"):
		%ResumeButton.pressed.connect(_on_resume_pressed)
	if has_node("SettingsButton"):
		%SettingsButton.pressed.connect(_on_settings_pressed)
	if has_node("SaveGameButton"):
		%SaveGameButton.pressed.connect(_on_save_pressed)
	if has_node("LoadGameButton"):
		%LoadGameButton.pressed.connect(_on_load_pressed)
	if has_node("BackToMenuButton"):
		%BackToMenuButton.pressed.connect(_on_back_to_menu_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			_on_resume_pressed()
		else:
			_set_pause_state(true)

func _set_pause_state(paused: bool) -> void:
	visible = paused
	get_tree().paused = paused

func _on_resume_pressed() -> void:
	_set_pause_state(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_settings_pressed() -> void:
	emit_signal("menu_action", "settings")
	_set_pause_state(false)

func _on_save_pressed() -> void:
	save_game()
	_set_pause_state(false)

func _on_load_pressed() -> void:
	load_game()
	_set_pause_state(false)

func _on_back_to_menu_pressed() -> void:
	get_tree().paused = false
	emit_signal("menu_action", "main_menu")

func save_game() -> void:
	var player := get_tree().get_first_node_in_group("player")
	var save_data := {
		"player_position": player.global_position if player else Vector3.ZERO,
		"health": player.health if player else 100,
		"chapter": 1
	}
	var file := FileAccess.open("user://savegame.dat", FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()

func load_game() -> void:
	var save_path := "user://savegame.dat"
	if FileAccess.file_exists(save_path):
		var file := FileAccess.open(save_path, FileAccess.READ)
		if file:
			var save_data = file.get_var()
			file.close()
			var player := get_tree().get_first_node_in_group("player")
			if player:
				player.global_position = save_data.get("player_position", Vector3.ZERO)
