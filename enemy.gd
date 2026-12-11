extends CharacterBody2D

var target
var move_speed: float = 72.0
var health: int = 2
var damage_timer: float = 0.0

func _ready() -> void:
    add_to_group("enemies")
    var sprite := Sprite2D.new()
    sprite.texture = load("res://assets/slime.png")
    sprite.scale = Vector2(0.72, 0.72)
    add_child(sprite)
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 21.0
    shape.shape = circle
    add_child(shape)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    var direction := global_position.direction_to(target.global_position)
    velocity = direction * move_speed
    move_and_slide()
    damage_timer -= delta
    if global_position.distance_to(target.global_position) < 42.0 and damage_timer <= 0.0:
        target.take_damage(10)
        damage_timer = 0.7

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        queue_free()
