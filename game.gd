extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const BULLET_SCRIPT = preload("res://scripts/bullet.gd")

var player
var enemy_spawn_timer := 0.0
var elapsed := 0.0
var score := 0
var game_over := false
var paused := false
var muted := false
var reduced_motion := false
var health_bar: ProgressBar
var score_label: Label
var time_label: Label
var message_label: Label
var restart_button: Button
var pause_button: Button
var mute_button: CheckButton
var motion_button: CheckButton
var feedback_label: Label
var screen_flash: ColorRect
var sfx_player: AudioStreamPlayer
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_setup_input()
	_make_background()
	_make_trees()
	_make_hud()
	_spawn_player()
	for i in range(7):
		_spawn_enemy()

func _setup_input() -> void:
	var binds := {"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN], "shoot": [KEY_SPACE]}
	for action in binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in binds[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)

func _process(delta: float) -> void:
	if game_over or paused:
		return
	elapsed += delta
	enemy_spawn_timer += delta
	if enemy_spawn_timer >= 2.2:
		enemy_spawn_timer = 0.0
		_spawn_enemy()
	time_label.text = "TIME  %02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	score_label.text = "CRYSTALS  %d" % score

func _make_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color("eaf4e9")
	bg.size = Vector2(960, 540)
	bg.z_index = -20
	add_child(bg)
	var grid := Node2D.new()
	grid.z_index = -19
	add_child(grid)
	for x in range(0, 960, 48):
		var line := Line2D.new()
		line.add_point(Vector2(x, 0)); line.add_point(Vector2(x, 540))
		line.default_color = Color(0.72, 0.83, 0.72, 0.22); line.width = 1
		grid.add_child(line)
	for y in range(0, 540, 48):
		var line := Line2D.new()
		line.add_point(Vector2(0, y)); line.add_point(Vector2(960, y))
		line.default_color = Color(0.72, 0.83, 0.72, 0.22); line.width = 1
		grid.add_child(line)

func _make_trees() -> void:
	var spots := [Vector2(100,100),Vector2(270,75),Vector2(480,100),Vector2(830,95),Vector2(160,390),Vector2(380,450),Vector2(700,420),Vector2(865,330),Vector2(570,270),Vector2(70,260),Vector2(760,190)]
	for p in spots:
		var tree := Sprite2D.new()
		tree.texture = load("res://assets/crystal_tree.png")
		tree.position = p
		tree.scale = Vector2(0.72,0.72)
		tree.z_index = 1
		add_child(tree)

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.custom_minimum_size = Vector2(270, 82)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new(); title.text = "CRYSTAL SURVIVOR"; title.add_theme_color_override("font_color", Color("245b55")); title.add_theme_font_size_override("font_size", 18)
	box.add_child(title)
	health_bar = ProgressBar.new(); health_bar.max_value = 100; health_bar.value = 100; health_bar.show_percentage = false; health_bar.custom_minimum_size.y = 16
	box.add_child(health_bar)
	score_label = Label.new(); score_label.position = Vector2(760, 18); score_label.text = "CRYSTALS  0"; score_label.add_theme_color_override("font_color", Color("245b55")); layer.add_child(score_label)
	time_label = Label.new(); time_label.position = Vector2(760, 42); time_label.text = "TIME  00:00"; time_label.add_theme_color_override("font_color", Color("245b55")); layer.add_child(time_label)
	var help := Label.new(); help.position = Vector2(16, 510); help.text = "MOVE: WASD / ARROWS     AIM: MOUSE     SHOOT: SPACE / CLICK"; help.add_theme_color_override("font_color", Color("294f48")); layer.add_child(help)
	message_label = Label.new(); message_label.position = Vector2(330, 195); message_label.size = Vector2(300, 70); message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; message_label.add_theme_font_size_override("font_size", 34); message_label.add_theme_color_override("font_color", Color("51306d")); layer.add_child(message_label)
	restart_button = _make_button(layer, "PLAY AGAIN", Vector2(410, 285), Vector2(140, 44), _restart)
	restart_button.visible = false
	pause_button = _make_button(layer, "PAUSE", Vector2(16, 105), Vector2(100, 38), _toggle_pause)
	mute_button = CheckButton.new(); mute_button.text = "Mute sound"; mute_button.position = Vector2(760, 75); mute_button.button_pressed = false; mute_button.toggled.connect(_on_mute_toggled); mute_button.focus_mode = Control.FOCUS_ALL; layer.add_child(mute_button)
	motion_button = CheckButton.new(); motion_button.text = "Reduce motion"; motion_button.position = Vector2(760, 105); motion_button.button_pressed = false; motion_button.toggled.connect(_on_motion_toggled); motion_button.focus_mode = Control.FOCUS_ALL; layer.add_child(motion_button)
	feedback_label = Label.new(); feedback_label.position = Vector2(360, 475); feedback_label.size = Vector2(240, 24); feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; feedback_label.text = "Keyboard focus: Tab to move, Enter to select"; feedback_label.add_theme_color_override("font_color", Color("294f48")); layer.add_child(feedback_label)
	screen_flash = ColorRect.new(); screen_flash.color = Color(1, 0.18, 0.12, 0); screen_flash.size = Vector2(960, 540); screen_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(screen_flash)
	sfx_player = AudioStreamPlayer.new(); layer.add_child(sfx_player)
	_add_touch_controls(layer)

func _make_button(parent: Node, caption: String, pos: Vector2, button_size: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _add_touch_controls(layer: CanvasLayer) -> void:
	var dpad := [["▲", "move_up", Vector2(95, 390)], ["▼", "move_down", Vector2(95, 462)], ["◀", "move_left", Vector2(23, 426)], ["▶", "move_right", Vector2(167, 426)]]
	for item in dpad:
		var b := Button.new(); b.text = item[0]; b.position = item[2]; b.size = Vector2(64, 58); b.focus_mode = Control.FOCUS_ALL; b.modulate = Color(1, 1, 1, 0.82)
		var action: String = item[1]
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		layer.add_child(b)
	var shoot_button := Button.new(); shoot_button.text = "SHOOT"; shoot_button.position = Vector2(820, 420); shoot_button.size = Vector2(112, 70); shoot_button.focus_mode = Control.FOCUS_ALL; shoot_button.modulate = Color(0.85, 0.95, 1, 0.9)
	shoot_button.button_down.connect(func(): Input.action_press("shoot"))
	shoot_button.button_up.connect(func(): Input.action_release("shoot"))
	layer.add_child(shoot_button)

func _spawn_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(480, 270)
	player.bullet_scene = _bullet_packed_scene()
	player.health_changed.connect(_on_health_changed)
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	add_child(player)

func _bullet_packed_scene() -> PackedScene:
	var scene := PackedScene.new()
	var node := Area2D.new(); node.set_script(BULLET_SCRIPT)
	scene.pack(node)
	return scene

func _spawn_enemy() -> void:
	if game_over or not is_instance_valid(player):
		return
	var enemy = CharacterBody2D.new()
	enemy.set_script(ENEMY_SCRIPT)
	var side := rng.randi_range(0, 3)
	if side == 0: enemy.position = Vector2(rng.randf_range(20,940), 15)
	elif side == 1: enemy.position = Vector2(rng.randf_range(20,940), 525)
	elif side == 2: enemy.position = Vector2(15, rng.randf_range(20,520))
	else: enemy.position = Vector2(945, rng.randf_range(20,520))
	enemy.target = player
	enemy.move_speed = rng.randf_range(60.0, 90.0) + min(elapsed * 0.35, 45.0)
	enemy.tree_exited.connect(_on_enemy_removed)
	add_child(enemy)

func _on_enemy_removed() -> void:
	if not game_over:
		score += 1
		_play_tone(880.0, 0.07)

func _on_health_changed(value: int) -> void:
	health_bar.value = value

func _on_player_damaged() -> void:
	if not reduced_motion:
		screen_flash.color = Color(1, 0.18, 0.12, 0.22)
		var tween := create_tween(); tween.tween_property(screen_flash, "color:a", 0.0, 0.22)
	_play_tone(180.0, 0.12)

func _on_player_died() -> void:
	game_over = true
	message_label.text = "GAME OVER"
	restart_button.visible = true
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	player.set_physics_process(false)

func _toggle_pause() -> void:
	if game_over:
		return
	paused = not paused
	get_tree().paused = paused
	pause_button.text = "RESUME" if paused else "PAUSE"
	message_label.text = "PAUSED" if paused else ""
	message_label.visible = paused

func _on_mute_toggled(value: bool) -> void:
	muted = value
	feedback_label.text = "Sound muted" if muted else "Sound enabled"

func _on_motion_toggled(value: bool) -> void:
	reduced_motion = value
	feedback_label.text = "Reduced motion on" if reduced_motion else "Full visual feedback on"

func _play_tone(frequency: float, duration: float) -> void:
	if muted or sfx_player == null:
		return
	var sample_rate := 22050
	var frames := int(sample_rate * duration)
	var data := PackedByteArray()
	for i in range(frames):
		var envelope := 1.0 - float(i) / float(frames)
		var sample := sin(TAU * frequency * float(i) / sample_rate) * envelope * 0.18
		var value := int(clamp(sample, -1.0, 1.0) * 32767.0)
		data.append(value & 0xff)
		data.append((value >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	sfx_player.stream = stream
	sfx_player.play()

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
