extends Area2D
# Parche en el suelo del jugador: "fuego" quema y "aceite" ralentiza a los enemigos encima.

const TICK := 0.5
const FADE_TIME := 0.5
const OIL_SLOW := 0.5
const FIRE_FPS := 10.0

var kind := "fuego"
var life := 2.5

var _t := 0.0
var _tick := 0.0
var _slowed: Array[Node2D] = []

func _ready() -> void:
	$Sprite.texture = load("res://game/parts/effects/sprites/%s_patch.png" % ("fire" if kind == "fuego" else "oil"))
	$Sprite.rotation = randf() * TAU if kind == "aceite" else 0.0
	$Sprite.flip_h = randf() < 0.5
	if kind == "fuego":
		$Sprite.hframes = 4
		$Sprite.position.y = -4
		$Light.enabled = true
	if kind == "aceite":
		body_entered.connect(func(b: Node2D):
			if b.has_method("set_oil_slow") and b not in _slowed:
				_slowed.append(b)
				b.set_oil_slow(OIL_SLOW))
		body_exited.connect(func(b: Node2D):
			if b in _slowed:
				_slowed.erase(b)
				if is_instance_valid(b):
					b.remove_oil_slow())

func _process(delta: float) -> void:
	_t += delta
	if kind == "fuego":
		$Sprite.frame = int(_t * FIRE_FPS) % 4
		$Light.energy = 0.8 + 0.25 * sin(_t * 17.0) + 0.1 * sin(_t * 41.0)
		_tick += delta
		if _tick >= TICK:
			_tick -= TICK
			for b in get_overlapping_bodies():
				if b.has_method("burn"):
					b.burn()
	modulate.a = clampf((life - _t) / FADE_TIME, 0.0, 1.0)
	if _t >= life:
		queue_free()

func _exit_tree() -> void:
	for b in _slowed:
		if is_instance_valid(b):
			b.remove_oil_slow()
	_slowed.clear()
