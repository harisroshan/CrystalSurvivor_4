extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 620.0
var life: float = 1.5

func _ready() -> void:
    var sprite := Sprite2D.new()
    sprite.texture = load("res://assets/energy_bullet.png")
    sprite.scale = Vector2(0.7, 0.7)
    add_child(sprite)
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 10.0
    shape.shape = circle
    add_child(shape)
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    life -= delta
    if life <= 0.0:
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("enemies"):
        body.call("take_damage", 1)
        queue_free()
