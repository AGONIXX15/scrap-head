extends Area2D

const IMPACT := preload("res://game/fx/impact.tscn")
const FRAME_DIST := 16.0

@export var speed := 220.0
@export var max_range := 520.0

var direction := Vector2.RIGHT
var damage := 1
var source_enemy: Node = null
var reflected := false

var _dist := 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var light: PointLight2D = get_node_or_null("Light")

func _ready() -> void:
	add_to_group("enemy_bullet")
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)

func reflect(new_dir: Vector2, bonus_damage := 1) -> void:
	if reflected or is_queued_for_deletion():
		return
	reflected = true
	remove_from_group("enemy_bullet")
	add_to_group("player_bullet")
	direction = new_dir.normalized()
	rotation = direction.angle()
	speed *= 1.35
	damage += bonus_damage
	_dist = 0.0
	collision_mask = 5
	if sprite:
		sprite.modulate = Color(0.4, 0.95, 1.0)
	if light:
		light.color = Color(0.35, 0.9, 1.0, 1.0)

func _physics_process(delta: float) -> void:
	var step := speed * delta
	position += direction * step
	_dist += step
	sprite.frame = int(_dist / FRAME_DIST) % sprite.hframes
	if _dist >= max_range:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if is_queued_for_deletion():
		return
	if reflected:
		if body.is_in_group("player"):
			return
		if body.has_method("hit"):
			body.hit(damage, direction)
	elif body.is_in_group("player"):
		var prev_hp: int = body.hp if "hp" in body else 0
		body.take_damage(damage)
		var cur_hp: int = body.hp if "hp" in body else 0
		if is_instance_valid(source_enemy) and prev_hp > cur_hp:
			source_enemy.record_damage_dealt(prev_hp - cur_hp)
	var fx := IMPACT.instantiate()
	fx.global_position = global_position
	fx.rotation = direction.angle() + PI
	get_tree().current_scene.add_child.call_deferred(fx)
	queue_free()
