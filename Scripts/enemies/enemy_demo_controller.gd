## Controller for EnemyDemo scene.
## Handles state display for testing.

extends Node3D

@onready var _enemies: Node3D = $Enemies
@onready var _label_e1: Label3D = $Labels/LabelEnemy1
@onready var _label_e2: Label3D = $Labels/LabelEnemy2


func _process(_delta: float) -> void:
	_update_labels()


func _update_labels() -> void:
	for child in _enemies.get_children():
		var enemy := child as EnemyController
		if enemy == null:
			continue

		var text := "State: %s\nPerception: %.2f" % [enemy.get_state_name(), enemy.get_perception_level()]

		if enemy.name == &"Enemy_1":
			_label_e1.text = "Enemy 1\n" + text
		elif enemy.name == &"Enemy_2":
			_label_e2.text = "Enemy 2\n" + text
