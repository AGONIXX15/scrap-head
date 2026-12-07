extends Node2D

const FIRE_EVERY := 0.55
const FIRE_RANGE := 320.0
const OFFSET := Vector2(-6.0, -7.0)

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D

var _cooldown := 0.25

func _process(delta: float) -> void:
	if not player or not is_instance_valid(player) or player.hp <= 0:
		return
	var facing: float = player.body.scale.x if player.body else 1.0
	position = Vector2(OFFSET.x * facing, OFFSET.y)

	_cooldown -= delta
	if _cooldown > 0.0:
		return

	var target: Vector2 = player.nearest_enemy(global_position, FIRE_RANGE)
	if target != Vector2.INF:
		var dir := global_position.direction_to(target)
		player.spawn_bullet(global_position, dir)
		Sfx.play("rivet_shot", global_position, 1.35, -6.0)
		_cooldown = FIRE_EVERY
