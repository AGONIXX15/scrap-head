extends Area2D

const LIFE := 3.0
const TICK := 0.5
const FADE_TIME := 0.5

var _t := 0.0
var _tick := 0.0

func _ready() -> void:
	$Sprite.rotation = randf() * TAU
	$Sprite.flip_h = randf() < 0.5

func refresh() -> void:
	_t = 0.0

func _process(delta: float) -> void:
	_t += delta
	_tick += delta
	if _tick >= TICK:
		_tick -= TICK
		for body in get_overlapping_bodies():
			if body.has_method("hit"):
				body.hit(1)
	modulate.a = clampf((LIFE - _t) / FADE_TIME, 0.0, 1.0)
	if _t >= LIFE:
		queue_free()
