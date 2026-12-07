extends Node2D

const CONE_RANGE := 105.0
const CONE_HALF_ANGLE := deg_to_rad(25.0)
const TICK_INTERVAL := 0.14
const SFX_INTERVAL := 0.28

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D
@onready var particles: CPUParticles2D = $Particles

var _firing := false
var _tick := 0.0
var _sfx_t := 0.0
var _aim_dir := Vector2.RIGHT
var _origin := Vector2.ZERO
var _pulse := 0.0

func _ready() -> void:
	z_index = 4
	if particles:
		particles.emitting = false

func _physics_process(delta: float) -> void:
	if not player or not is_instance_valid(player) or player.hp <= 0:
		_set_firing(false)
		return

	var aim: Vector2 = player.nearest_enemy(player.global_position, CONE_RANGE + 30.0) if player.auto_aim else get_global_mouse_position()
	var wants_fire: bool = aim != Vector2.INF and (player.auto_aim or Input.is_action_pressed("shoot"))

	if wants_fire:
		_origin = player.muzzle.global_position if player.muzzle else player.global_position
		_aim_dir = player.arm.global_position.direction_to(aim) if player.arm else player.global_position.direction_to(aim)
		_set_firing(true)
		_pulse += delta * 18.0

		if particles:
			particles.global_position = _origin
			particles.direction = _aim_dir

		_tick -= delta
		if _tick <= 0.0:
			_tick = TICK_INTERVAL
			_damage_cone()

		_sfx_t -= delta
		if _sfx_t <= 0.0:
			_sfx_t = SFX_INTERVAL
			Sfx.play("explosion", _origin, 1.8, -14.0, 0.12)
	else:
		_set_firing(false)
		_tick = 0.0

	queue_redraw()

func _set_firing(active: bool) -> void:
	_firing = active
	if particles:
		particles.emitting = active

func _damage_cone() -> void:
	var dmg: int = maxi(player.damage, 1)
	for e: Node2D in Spatial.near(_origin, CONE_RANGE):
		var to_e := _origin.direction_to(e.global_position)
		if absf(_aim_dir.angle_to(to_e)) <= CONE_HALF_ANGLE:
			if e.has_method("hit"):
				e.hit(dmg, to_e)
			if e.has_method("burn"):
				e.burn()

func _draw() -> void:
	if not _firing:
		return
	var local_origin := to_local(_origin)
	var len_var := CONE_RANGE * (0.9 + 0.1 * sin(_pulse))
	var left_pt := local_origin + _aim_dir.rotated(-CONE_HALF_ANGLE * 0.78) * len_var
	var right_pt := local_origin + _aim_dir.rotated(CONE_HALF_ANGLE * 0.78) * len_var
	var mid_pt := local_origin + _aim_dir * (len_var * 0.65)
	draw_colored_polygon(PackedVector2Array([local_origin, left_pt, right_pt]), Color(1.0, 0.42, 0.08, 0.22))
	var inner_l := local_origin + _aim_dir.rotated(-CONE_HALF_ANGLE * 0.42) * (len_var * 0.65)
	var inner_r := local_origin + _aim_dir.rotated(CONE_HALF_ANGLE * 0.42) * (len_var * 0.65)
	draw_colored_polygon(PackedVector2Array([local_origin, inner_l, mid_pt, inner_r]), Color(1.0, 0.85, 0.25, 0.3))
