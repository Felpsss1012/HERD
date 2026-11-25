extends SceneTree
## TAREFA 002 — Validação automatizada do protótipo de personagem 2D em 3D.
##
## Executar com:
##   godot --headless --path . -s res://tests/validate_character_prototype.gd
##
## Verifica: estrutura do controlador/colisão/sprite/câmera, inputs,
## conflito de câmeras, movimento em oito direções (diagonal normalizada),
## colisões com paredes e obstáculos, orientação do sprite em quatro
## direções relativas à câmera, acompanhamento da câmera, gravidade e
## independência em relação à taxa de quadros.
##
## Sai com código 0 quando todas as verificações passam e 1 caso contrário.
## Limitação: este teste é headless e NÃO valida aparência visual
## (enquadramento, pixel art, iluminação) — inspeção manual necessária.

const MAIN_SCENE_PATH: String = "res://Scenes/core/main.tscn"
const PLAYER_SCENE_PATH: String = "res://Scenes/Player.tscn"

const PLAYER_ROOT_PATH: String = "WorldTest/Player"
const BODY_PATH: String = "WorldTest/Player/CharacterBody3D"
const SPRITE_PATH: String = "WorldTest/Player/CharacterBody3D/AnimatedSprite3D"
const CAMERA_PATH: String = "WorldTest/Player/Camera3D"
const OVERVIEW_CAMERA_PATH: String = "OverviewCamera"

const REQUIRED_ACTIONS: Array[String] = [
	"move_left",
	"move_right",
	"move_up",
	"move_down",
]

const REQUIRED_SPRITE_ANIMATIONS: Array[String] = [
	"down-idle",
	"up-idle",
	"right-idle",
]

## Casos de orientação: direção pressionada → animação esperada (esquerda
## usa flip_h sobre o sprite da direita, pois não há spritesheet próprio).
const FACING_CASES: Array[Dictionary] = [
	{"action": "move_up", "animation": "up-idle", "flip": false},
	{"action": "move_down", "animation": "down-idle", "flip": false},
	{"action": "move_right", "animation": "right-idle", "flip": false},
	{"action": "move_left", "animation": "right-idle", "flip": true},
]

const MOVE_SPEED_TOLERANCE: float = 0.15
const DIAGONAL_SPEED_TOLERANCE: float = 0.2

var _failures: Array[String] = []


func _init() -> void:
	_run()


func _run() -> void:
	_check_input_actions()
	_check_player_scene_structure()
	await process_frame
	await _check_runtime_behaviour()
	_report()


func _ok(message: String) -> void:
	print("[OK]   ", message)


func _fail(message: String) -> void:
	_failures.append(message)
	print("[FAIL] ", message)


# ---------------------------------------------------------------------------
# Helpers de sincronização
# ---------------------------------------------------------------------------

## Espera N quadros de processamento (garante que _process já rodou).
func _wait_idle(frames: int) -> void:
	for _i in frames:
		await process_frame


## Espera N passos de física (independe da taxa de quadros do render).
func _wait_physics(frames: int) -> void:
	for _i in frames:
		await physics_frame


## Espera N passos de física e sincroniza com os quadros de processamento,
## garantindo que o último _physics_process e o _process correspondente já
## tenham executado antes de ler estado (robusto em modo headless).
func _sync_after_physics(physics_steps: int) -> void:
	for _i in physics_steps:
		await physics_frame
	await process_frame
	await process_frame


## Espera tempo real (para a câmera suavizada convergir em qualquer ritmo).
func _wait_real_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _horizontal_speed(velocity_value: Vector3) -> float:
	return Vector2(velocity_value.x, velocity_value.z).length()


func _wait_until_stopped(body: CharacterBody3D, max_frames: int = 120) -> void:
	for _i in max_frames:
		if _horizontal_speed(body.velocity) < 0.05 and body.is_on_floor():
			return
		await physics_frame


func _has_property(object: Object, property_name: String) -> bool:
	for property_info in object.get_property_list():
		if String(property_info.name) == property_name:
			return true
	return false


func _release_all_actions() -> void:
	for action_name in REQUIRED_ACTIONS:
		Input.action_release(action_name)


## Move o personagem para uma posição controlada e espera assentar —
## garante caminho livre para as verificações de movimento.
func _teleport_player(body: CharacterBody3D, target: Vector3) -> void:
	_release_all_actions()
	body.global_position = target
	body.velocity = Vector3.ZERO
	await _wait_physics(30)


# ---------------------------------------------------------------------------
# 1. Inputs registrados
# ---------------------------------------------------------------------------

func _check_input_actions() -> void:
	for action_name in REQUIRED_ACTIONS:
		if not InputMap.has_action(action_name):
			_fail("Ação de input ausente: " + action_name)
		elif InputMap.action_get_events(action_name).is_empty():
			_fail("Ação de input sem eventos: " + action_name)
		else:
			_ok("Ação de input com eventos: " + action_name)


# ---------------------------------------------------------------------------
# 2. Estrutura da cena do personagem
# ---------------------------------------------------------------------------

func _check_player_scene_structure() -> void:
	var packed: PackedScene = load(PLAYER_SCENE_PATH) as PackedScene
	if packed == null:
		_fail("Não foi possível carregar " + PLAYER_SCENE_PATH)
		return

	var player_root: Node = packed.instantiate()
	if player_root == null:
		_fail("Não foi possível instanciar a cena do personagem.")
		return

	# Raiz sem escalas anômalas (correção da anomalia da TAREFA 001).
	if player_root is Node3D and not (player_root as Node3D).scale.is_equal_approx(Vector3.ONE):
		_fail("Raiz do Player tem escala não unitária: %s" % str((player_root as Node3D).scale))
	else:
		_ok("Raiz do Player com escala unitária (sem anomalia herdada).")

	var body: CharacterBody3D = player_root.get_node_or_null("CharacterBody3D") as CharacterBody3D
	if body == null:
		_fail("CharacterBody3D ausente em Player.tscn.")
		player_root.free()
		return
	_ok("CharacterBody3D presente.")

	if body.get_script() != null and body.get_script().resource_path == "res://Scripts/player.gd":
		_ok("Controlador (Scripts/player.gd) anexado ao CharacterBody3D.")
	else:
		_fail("Controlador Scripts/player.gd não está anexado ao CharacterBody3D.")

	for property_name in ["move_speed", "acceleration", "deceleration", "gravity"]:
		if _has_property(body, property_name):
			_ok("Propriedade exportada presente: " + property_name)
		else:
			_fail("Propriedade exportada ausente: " + property_name)

	# Colisão: forma presente, sem escala deformada no nó.
	var collision: CollisionShape3D = body.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision == null:
		_fail("CollisionShape3D ausente.")
	else:
		var box: BoxShape3D = collision.shape as BoxShape3D
		if box == null:
			_fail("A colisão do personagem não é BoxShape3D.")
		elif not collision.scale.is_equal_approx(Vector3.ONE):
			_fail("CollisionShape3D tem escala de nó não unitária (deformação): %s" % str(collision.scale))
		elif box.size.x <= 0.0 or box.size.y <= 0.0 or box.size.z <= 0.0:
			_fail("BoxShape3D com tamanho inválido: %s" % str(box.size))
		else:
			_ok("Colisão BoxShape3D válida e sem escala deformada: %s" % str(box.size))

	# Sprite: script de apresentação, pixel_size e animações das 4 direções.
	var sprite: AnimatedSprite3D = body.get_node_or_null("AnimatedSprite3D") as AnimatedSprite3D
	if sprite == null:
		_fail("AnimatedSprite3D ausente.")
	else:
		if sprite.get_script() != null and sprite.get_script().resource_path == "res://Scripts/player_visual.gd":
			_ok("Apresentação (Scripts/player_visual.gd) anexada ao AnimatedSprite3D.")
		else:
			_fail("Scripts/player_visual.gd não está anexada ao AnimatedSprite3D.")
		if not sprite.scale.is_equal_approx(Vector3.ONE):
			_fail("AnimatedSprite3D tem escala de nó não unitária (deformação): %s" % str(sprite.scale))
		else:
			_ok("AnimatedSprite3D sem escala deformada (tamanho via pixel_size).")
		if sprite.pixel_size <= 0.0:
			_fail("pixel_size inválido: %s" % str(sprite.pixel_size))
		else:
			_ok("pixel_size definido: %s" % str(sprite.pixel_size))
		if sprite.sprite_frames == null:
			_fail("SpriteFrames ausente.")
		else:
			for anim_name in REQUIRED_SPRITE_ANIMATIONS:
				if sprite.sprite_frames.has_animation(anim_name):
					_ok("Animação presente: " + anim_name)
				else:
					_fail("Animação ausente: " + anim_name)

	# Câmera: script de acompanhamento e propriedades exportadas.
	var camera: Camera3D = player_root.get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		_fail("Camera3D ausente em Player.tscn.")
	else:
		if camera.get_script() != null and camera.get_script().resource_path == "res://Scripts/follow_camera.gd":
			_ok("Câmera (Scripts/follow_camera.gd) anexada à Camera3D.")
		else:
			_fail("Scripts/follow_camera.gd não está anexada à Camera3D.")
		for property_name in ["distance", "pitch_degrees", "follow_sharpness", "target_path"]:
			if _has_property(camera, property_name):
				_ok("Propriedade de câmera presente: " + property_name)
			else:
				_fail("Propriedade de câmera ausente: " + property_name)

	player_root.free()


# ---------------------------------------------------------------------------
# 3. Comportamento em runtime (cena principal)
# ---------------------------------------------------------------------------

func _check_runtime_behaviour() -> void:
	var main: Node = load(MAIN_SCENE_PATH).instantiate()
	if main == null:
		_fail("Não foi possível instanciar a cena principal.")
		return
	root.add_child(main)

	var body: CharacterBody3D = main.get_node_or_null(BODY_PATH) as CharacterBody3D
	var sprite: AnimatedSprite3D = main.get_node_or_null(SPRITE_PATH) as AnimatedSprite3D
	var camera: Camera3D = main.get_node_or_null(CAMERA_PATH) as Camera3D
	var overview: Camera3D = main.get_node_or_null(OVERVIEW_CAMERA_PATH) as Camera3D

	if body == null or sprite == null or camera == null:
		_fail("Nós do personagem/câmera ausentes na cena principal.")
		main.free()
		return

	# --- Gravidade + assentamento -----------------------------------------
	await _wait_physics(60)
	if body.is_on_floor():
		_ok("Gravidade e colisão com o chão funcionam (personagem assentou).")
	else:
		_fail("Personagem não está no chão após assentar (gravidade/colisão).")

	# --- Conflito de câmeras ------------------------------------------------
	var current_count: int = 0
	var current_camera: Camera3D = null
	for node in main.find_children("*", "Camera3D", true, false):
		var cam := node as Camera3D
		if cam != null and cam.current:
			current_count += 1
			current_camera = cam
	if current_count != 1:
		_fail("Esperava exatamente 1 câmera ativa; encontradas: %d" % current_count)
	elif current_camera != camera:
		_fail("A câmera ativa não é a câmera do Player.")
	else:
		_ok("Exatamente 1 câmera ativa: câmera do Player (follow_camera.gd).")

	if overview != null and not overview.current:
		_ok("OverviewCamera preservada e inativa.")
	elif overview == null:
		_fail("OverviewCamera ausente (não deve ser removida).")
	else:
		_fail("OverviewCamera está ativa (conflito de câmeras).")

	# --- Transformação da câmera corrigida ---------------------------------
	var basis: Basis = camera.global_transform.basis
	var orthonormal: bool = (
		absf(basis.x.length_squared() - 1.0) < 0.01
		and absf(basis.y.length_squared() - 1.0) < 0.01
		and absf(basis.z.length_squared() - 1.0) < 0.01
		and absf(basis.x.dot(basis.y)) < 0.01
		and absf(basis.x.dot(basis.z)) < 0.01
		and absf(basis.y.dot(basis.z)) < 0.01
	)
	if orthonormal:
		_ok("Transformação global da câmera é ortogonal (anomalia corrigida).")
	else:
		_fail("Transformação global da câmera NÃO é ortogonal.")
	if camera.global_position.length() < 50.0:
		_ok("Câmera em distância razoável do mundo: %s" % str(camera.global_position))
	else:
		_fail("Câmera muito distante (indício da anomalia antiga): %s" % str(camera.global_position))

	var move_speed: float = float(body.get("move_speed"))

	# --- Enquadramento inicial da câmera -----------------------------------
	await _wait_real_seconds(0.6)
	_assert_camera_framing(camera, body, "inicial")

	# --- Orientação do sprite nas quatro direções --------------------------
	await _check_facing_cases(body, sprite)

	# --- Movimento diagonal normalizado ------------------------------------
	# Posição controlada: caminho livre até a parede leste (o pilastro fica
	# fora da rota em z=0), para medir a velocidade sem colisão intermediária.
	await _teleport_player(body, Vector3(0.0, 0.8, 0.0))
	Input.action_press("move_right")
	Input.action_press("move_up")
	await _wait_physics(25)
	var diagonal_velocity: Vector3 = body.velocity
	var diagonal_speed: float = _horizontal_speed(diagonal_velocity)
	if absf(diagonal_speed - move_speed) <= DIAGONAL_SPEED_TOLERANCE:
		_ok("Diagonal normalizada: velocidade %.2f ≈ move_speed %.2f" % [diagonal_speed, move_speed])
	else:
		_fail("Diagonal não normalizada: velocidade %.2f (esperado %.2f)" % [diagonal_speed, move_speed])
	if diagonal_velocity.x > 0.5 and diagonal_velocity.z < -0.5:
		_ok("Movimento relativo à câmera: W+D move para -Z (longe) e +X (direita).")
	else:
		_fail("Movimento relativo à câmera incorreto no diagonal: %s" % str(diagonal_velocity))
	_release_all_actions()
	await _wait_until_stopped(body)

	# --- Colisão com parede (limite do ambiente de teste) ------------------
	await _teleport_player(body, Vector3(0.0, 0.8, 0.0))
	Input.action_press("move_right")
	await _wait_physics(60)
	var wall_x1: float = body.global_position.x
	await _wait_physics(120)
	var wall_x2: float = body.global_position.x
	_release_all_actions()
	await _wait_until_stopped(body)
	if wall_x2 - wall_x1 < 0.05 and wall_x2 > 2.0:
		_ok("Colisão com parede: personagem parou em x=%.2f." % wall_x2)
	else:
		_fail("Colisão com parede falhou: x1=%.2f x2=%.2f." % [wall_x1, wall_x2])

	# --- Colisão com obstáculo (laje de referência) ------------------------
	await _teleport_player(body, Vector3(0.0, 0.8, 0.0))
	Input.action_press("move_down")
	await _wait_physics(60)
	var slab_z1: float = body.global_position.z
	await _wait_physics(60)
	var slab_z2: float = body.global_position.z
	_release_all_actions()
	await _wait_until_stopped(body)
	if slab_z2 - slab_z1 < 0.05 and slab_z2 > 0.9:
		_ok("Colisão com obstáculo: personagem parou em z=%.2f." % slab_z2)
	else:
		_fail("Colisão com obstáculo falhou: z1=%.2f z2=%.2f." % [slab_z1, slab_z2])

	# --- Velocidade independente da taxa de quadros ------------------------
	await _check_tick_rate_independence(body, move_speed)

	# --- Enquadramento final da câmera (após percurso) ---------------------
	await _wait_real_seconds(0.6)
	_assert_camera_framing(camera, body, "final")

	# --- Estado final -------------------------------------------------------
	if body.is_on_floor():
		_ok("Personagem permanece no chão ao final dos testes.")
	else:
		_fail("Personagem não está no chão ao final dos testes.")
	var final_speed: float = _horizontal_speed(body.velocity)
	if final_speed < 0.05:
		_ok("Velocidade zerada após soltar os inputs (desaceleração).")
	else:
		_fail("Velocidade residual após soltar inputs: %.3f" % final_speed)

	_release_all_actions()
	main.free()


func _check_facing_cases(body: CharacterBody3D, sprite: AnimatedSprite3D) -> void:
	for case in FACING_CASES:
		var action_name: String = case["action"]
		var expected_animation: String = case["animation"]
		var expected_flip: bool = case["flip"]

		Input.action_press(action_name)
		# 6 passos de física: velocidade ultrapassa o limiar; sincroniza com
		# os quadros de processamento para o _process do sprite rodar.
		await _sync_after_physics(6)
		if sprite.animation == StringName(expected_animation) and sprite.flip_h == expected_flip:
			_ok("Orientação '%s' → %s (flip_h=%s)." % [action_name, expected_animation, str(expected_flip)])
		else:
			_fail(
				"Orientação '%s' incorreta: animação=%s flip_h=%s (esperado %s / %s)."
				% [action_name, str(sprite.animation), str(sprite.flip_h), expected_animation, str(expected_flip)]
			)
		Input.action_release(action_name)
		await _wait_until_stopped(body, 60)


func _check_tick_rate_independence(body: CharacterBody3D, move_speed: float) -> void:
	# Posição controlada para garantir caminho livre (teste de bancada).
	body.global_position = Vector3(0.0, 0.8, 0.0)
	body.velocity = Vector3.ZERO
	await _wait_physics(30)

	var original_ticks: int = Engine.physics_ticks_per_second
	var start_position: Vector3

	# Taxa baixa: 10 passos de física = 1/3 s.
	Engine.physics_ticks_per_second = 30
	start_position = body.global_position
	Input.action_press("move_left")
	await _wait_physics(10)
	var speed_low: float = _horizontal_speed(body.velocity)
	var distance_low: float = body.global_position.distance_to(start_position)
	Input.action_release("move_left")
	await _wait_until_stopped(body)

	# Taxa alta: 40 passos de física = 1/3 s (mesmo tempo físico).
	Engine.physics_ticks_per_second = 120
	start_position = body.global_position
	Input.action_press("move_left")
	await _wait_physics(40)
	var speed_high: float = _horizontal_speed(body.velocity)
	var distance_high: float = body.global_position.distance_to(start_position)
	Input.action_release("move_left")
	await _wait_until_stopped(body)

	Engine.physics_ticks_per_second = original_ticks

	if absf(speed_low - move_speed) <= MOVE_SPEED_TOLERANCE \
			and absf(speed_high - move_speed) <= MOVE_SPEED_TOLERANCE:
		_ok(
			"Velocidade estável em 30 e 120 TPS: %.2f / %.2f (move_speed=%.2f)"
			% [speed_low, speed_high, move_speed]
		)
	else:
		_fail(
			"Velocidade variou com a taxa de quadros: 30 TPS=%.2f, 120 TPS=%.2f (move_speed=%.2f)"
			% [speed_low, speed_high, move_speed]
		)

	if distance_low > 0.5 and absf(distance_low - distance_high) <= 0.25:
		_ok(
			"Distância por 1/3 s equivalente entre taxas: %.2f (30 TPS) vs %.2f (120 TPS)"
			% [distance_low, distance_high]
		)
	else:
		_fail(
			"Distância por tempo igual divergiu: %.2f (30 TPS) vs %.2f (120 TPS)"
			% [distance_low, distance_high]
		)


func _assert_camera_framing(camera: Camera3D, body: CharacterBody3D, label: String) -> void:
	var to_player: Vector3 = camera.global_position - body.global_position
	var horizontal_distance: float = Vector2(to_player.x, to_player.z).length()
	var vertical_difference: float = to_player.y

	# Valores esperados derivados da configuração da câmera (ângulo/distância).
	var configured_distance: float = float(camera.get("distance"))
	var pitch: float = deg_to_rad(float(camera.get("pitch_degrees")))
	var aim_height: float = float(camera.get("aim_height"))
	var expected_horizontal: float = configured_distance * cos(pitch)
	var expected_vertical: float = aim_height + configured_distance * sin(pitch)

	if absf(horizontal_distance - expected_horizontal) <= 1.0 \
			and absf(vertical_difference - expected_vertical) <= 1.0:
		_ok(
			"Câmera %s acompanhando e inclinada: horizontal=%.2f (esperado %.2f), altura=%.2f (esperado %.2f)"
			% [label, horizontal_distance, expected_horizontal, vertical_difference, expected_vertical]
		)
	else:
		_fail(
			"Câmera %s fora do enquadramento: horizontal=%.2f (esperado %.2f), altura=%.2f (esperado %.2f)"
			% [label, horizontal_distance, expected_horizontal, vertical_difference, expected_vertical]
		)


# ---------------------------------------------------------------------------
# Relatório
# ---------------------------------------------------------------------------

func _report() -> void:
	print("")
	if _failures.is_empty():
		print("RESULTADO: APROVADO — todas as verificações do protótipo passaram.")
		quit(0)
	else:
		print("RESULTADO: REPROVADO — ", _failures.size(), " falha(s):")
		for failure in _failures:
			print("  - ", failure)
		quit(1)
