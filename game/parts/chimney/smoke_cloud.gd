extends Node2D

const RADIUS := 22.0
const LIFE := 2.6
const TICK := 0.45
const DAMAGE := 1
const DRIFT_SPEED := 8.0

var _age := 0.0
var _tick := 0.1
var _drift := Vector2.ZERO
var _puffs: Array[Dictionary] = []

func _ready() -> void:
	z_index = 2
	_drift = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, -0.2)).normalized() * DRIFT_SPEED
	for i in 4:
		_puffs.append({
			"offset": Vector2(randf_range(-7.0, 7.0), randf_range(-5.0, 5.0)),
			"radius": randf_range(8.0, 13.0),
			"shade": randf_range(0.18, 0.3),
		})

func _process(delta: float) -> void:
	_age += delta
	position += _drift * delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		for e: Node2D in Spatial.near(global_position, RADIUS):
			if e.has_method("hit"):
				e.hit(DAMAGE, global_position.direction_to(e.global_position))

	if _age >= LIFE:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var t := _age / LIFE
	var alpha := clampf((1.0 - t) * 1.35, 0.0, 0.65)
	var grow := 0.75 + t * 0.55
	for p in _puffs:
		var s: float = p.shade
		draw_circle(p.offset * grow, p.radius * grow, Color(s, s * 1.12, s * 0.9, alpha))
