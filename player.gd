extends CharacterBody2D

signal health_changed(current_health: int)
signal died
signal damaged

@export var move_speed: float = 260.0
@export var max_health: int = 100
var health: int = 100
var bullet_scene: PackedScene
var shoot_timer: float = 0.0
var shoot_delay: float = 0.22

func _ready() -> void:
	health = max_health
	add_to_group("player")
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/player_robot.png")
	sprite.scale = Vector2(0.72, 0.72)
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	shape.shape = circle
	add_child(shape)

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vector * move_speed
	move_and_slide()
	global_position.x = clamp(global_position.x, 28.0, 932.0)
	global_position.y = clamp(global_position.y, 28.0, 512.0)
	var aim_target := get_global_mouse_position()
	if DisplayServer.is_touchscreen_available():
		var nearest: Node2D = null
		var nearest_distance := INF
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var distance: float = global_position.distance_squared_to(enemy.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = enemy
		if is_instance_valid(nearest):
			aim_target = nearest.global_position
	look_at(aim_target)
	shoot_timer -= delta
	if (Input.is_action_pressed("shoot") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and shoot_timer <= 0.0:
		shoot(aim_target)
		shoot_timer = shoot_delay

func shoot(aim_target: Vector2) -> void:
	if bullet_scene == null:
		return
	var direction := (aim_target - global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position + direction * 28.0
	bullet.direction = direction

func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health)
	damaged.emit()
	if health <= 0:
		died.emit()
