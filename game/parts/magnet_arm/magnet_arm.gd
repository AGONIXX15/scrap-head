extends Node2D

const REFLECT_RADIUS := 42.0
const FIELD_COLOR := Color(0.35, 0.85, 1.0, 0.28)
const PULSE_COLOR := Color(0.55, 0.95, 1.0, 0.85)
const PULSE_TIME := 0.22

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D

var _pulse := 0.0
var _time := 0.0

func _ready() -> void:
	z_index = 4

func _physics_process(delta: float) -> void:
	if not player or not is_instance_valid(player) or player.hp <= 0:
		return
	_time += delta
	if _pulse > 0.0:
		_pulse = maxf(0.0, _pulse - delta / PULSE_TIME)

	var center := player.global_position
	for shot in get_tree().get_nodes_in_group("enemy_bullet"):
		if not is_instance_valid(shot) or not (shot is Node2D):
			continue
		if shot.global_position.distance_to(center) <= REFLECT_RADIUS and shot.has_method("reflect"):
			var target: Vector2 = player.nearest_enemy(shot.global_position, 420.0)
			var new_dir: Vector2
			if target != Vector2.INF:
				new_dir = shot.global_position.direction_to(target)
			elif "source_enemy" in shot and is_instance_valid(shot.source_enemy):
				new_dir = shot.global_position.direction_to(shot.source_enemy.global_position)
			else:
				new_dir = -shot.direction
			shot.reflect(new_dir, maxi(player.damage, 1))
			Sfx.play("ricochet", shot.global_position)
			Juice.shake(1.2)
			_pulse = 1.0

	queue_redraw()

func _draw() -> void:
	var r := REFLECT_RADIUS * (0.94 + 0.04 * sin(_time * 4.0))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 28, FIELD_COLOR, 1.2)
	if _pulse > 0.0:
		var c := PULSE_COLOR
		c.a *= _pulse
		draw_arc(Vector2.ZERO, REFLECT_RADIUS * (1.0 + (1.0 - _pulse) * 0.25), 0.0, TAU, 28, c, 2.5)
