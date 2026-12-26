class_name GameManager
extends Node

## Gerenciador principal do jogo.
## Controla estados do jogo, menus e cenas.

enum GameState { MENU, PLAYING, PAUSED, SETTINGS, CREDITS, TRANSITION }

signal game_state_changed(old_state: GameState, new_state: GameState)
signal game_loaded()

@export var start_scene: String = "res://Scenes/world_test.tscn"
@export var enable_debug_hud: bool = true

var current_state: GameState = GameState.MENU
var last_save_position: Vector3 = Vector3.ZERO

func _ready() -> void:
	if OS.has_feature("editor"):
		print("HERD GameManager inicializado")

func change_state(new_state: GameState) -> void:
	var old_state := current_state
	current_state = new_state
	emit_signal("game_state_changed", old_state, new_state)

func start_game() -> void:
	change_state(GameState.TRANSITION)

func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)
		get_tree().paused = true
	elif current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)
		get_tree().paused = false

func save_game() -> void:
	var save_data := {
		"game_state": current_state,
		"last_position": last_save_position,
		"timestamp": Time.get_unix_time_from_system()
	}
	var file := FileAccess.open("user://herd_save.dat", FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()

func load_game() -> bool:
	var save_path := "user://herd_save.dat"
	if FileAccess.file_exists(save_path):
		var file := FileAccess.open(save_path, FileAccess.READ)
		if file:
			var save_data: Variant = file.get_var()
			file.close()
			if save_data is Dictionary:
				last_save_position = save_data.get("last_position", Vector3.ZERO)
			emit_signal("game_loaded")
			return true
	return false

func has_save_data() -> bool:
	return FileAccess.file_exists("user://herd_save.dat")