extends Node

signal wave_started(n: int)
signal wave_cleared(n: int)
signal all_waves_cleared
signal tick(dt: float)

const WORKSHOP := preload("res://game/workshop/workshop.tscn")
const WARNING := preload("res://game/level/spawn_warning.tscn")
const ARENA := Vector2(1280, 720)
const MARGIN := 48.0
const MAX_ENEMIES := 80
const MIN_DIST := 200.0
const SPAWN_TRIES := 8
const INTERIOR_MIN_DIST := 280.0
const OXIDADO := "res://game/enemies/oxidado/oxidado.tscn"
const SPARK := "res://game/enemies/chispa/chispa.tscn"
const RIVETER := "res://game/enemies/remachadora/remachadora.tscn"
const INTERIOR := [RIVETER]
const PRESS := "res://game/enemies/prensa/prensa.tscn"
const RECICLADORA := "res://game/enemies/recicladora/recicladora.tscn"
const MUSIC_MAX_PITCH := 1.1
const MUSIC_MIN_CUTOFF := 900.0
const MUSIC_MAX_CUTOFF := 20000.0
const MUSIC_SMOOTH := 1.5
# time: duración (s), spawn_time: ventana de aparición (s), interval: segundos entre tandas, burst: enemigos por tanda, cap: tope de vivos
const WAVES := [
	{"time": 40.0, "spawn_time": 28.0, "interval": 1.35, "burst": 1, "cap": 12, "mix": {OXIDADO: 1.0}},
	{"time": 40.0, "spawn_time": 28.0, "interval": 1.25, "burst": 2, "cap": 18, "mix": {OXIDADO: 3.0, SPARK: 2.0}},
	{"time": 40.0, "spawn_time": 28.0, "interval": 1.05, "burst": 2, "cap": 28, "mix": {OXIDADO: 3.0, SPARK: 2.0, RIVETER: 1.2}},
	{"time": 40.0, "spawn_time": 28.0, "interval": 0.95, "burst": 3, "cap": 40, "mix": {OXIDADO: 4.0, SPARK: 3.0, RIVETER: 1.5, PRESS: 1.2}},
	{"time": 40.0, "spawn_time": 28.0, "interval": 1.15, "burst": 4, "cap": 52, "mix": {OXIDADO: 4.0, SPARK: 3.0, RIVETER: 2.0, PRESS: 2.0}},
]
# Capítulo de cada oleada: tarjeta de historia, tinte ambiental y semillas de piso/distribución
const ZONES := [
	{"name": "ZONA 1 · PATIO DE CHATARRA", "story": "ScrapHead despierta entre los restos.\nNora, por radio: \"Sal de ahí, chatarrita. Yo te guío.\"",
		"tint": Color(0.48, 0.54, 0.64), "floor_seed": 6, "layout_seed": 11},
	{"name": "ZONA 2 · CINTAS DE MONTAJE", "story": "La radio de Nora se corta a ratos.\nLas máquinas ya saben que estás despierto.",
		"tint": Color(0.56, 0.52, 0.62), "floor_seed": 17, "layout_seed": 22},
	{"name": "ZONA 3 · FUNDICIÓN", "story": "Nora asegura que una sola máquina mueve todo desde el fondo.\nHay que bajar más.",
		"tint": Color(0.68, 0.5, 0.42), "floor_seed": 29, "layout_seed": 33},
	{"name": "ZONA 4 · TÚNELES DE RECICLAJE", "story": "Una señal roja late en la oscuridad.\nEntre el ruido, la voz de Nora: \"Es ella... la Recicladora.\"",
		"tint": Color(0.42, 0.55, 0.5), "floor_seed": 41, "layout_seed": 44},
	{"name": "ZONA 5 · NÚCLEO DE LA RECICLADORA", "story": "El núcleo late bajo tus pies.\nAquí termina la máquina... o la última señal de Nora.",
		"tint": Color(0.62, 0.42, 0.5), "floor_seed": 53, "layout_seed": 55},
]
const BARREL := preload("res://game/objects/barrel/barrel.tscn")
const BARREL_COUNT := 8
const SPOT_MARGIN := 90.0
const SPOT_GAP := 56.0
const SPOT_PLAYER_CLEAR := 120.0
const SPOT_TRIES := 50
const FADE_TIME := 0.5
const CHAPTER_IN := 0.4
const CHAPTER_HOLD := 3.0
const CHAPTER_SIZE := 14
const CHAPTER_OUTLINE := 4
const ELITE_FROM_WAVE := 3
const ELITE_CHANCE := 0.12
const CHAIN_DELAY := 0.08
const SCRAP_PULL_TIME := 2.5
# Salida entre zonas: el muro derecho se abre, el jugador sale por ahí y entra a la siguiente zona por la izquierda
const EXIT_X := ARENA.x - 16.0
const ENTRY_POS := Vector2(MARGIN + 32.0, ARENA.y / 2.0)
const EXIT_BLINK := 0.5

const BANNER_SIZE := 48
const BANNER_OUTLINE := 10
const BANNER_IN := 0.3
const BANNER_HOLD := 1.8
const BANNER_OUT := 0.4
const BANNER_START_SCALE := 2.5
const CLOCK_SIZE := 24
const CLOCK_OUTLINE := 6
const CLOCK_TOP := 10.0
const WARN_LAST_SECONDS := 5.0
const EARLY_BONUS_PER_SEC := 1.0
const AMBER := Color("ffb02e")
const ORANGE := Color("ff7a1a")
const RED_WARN := Color("ff394d")
const OUTLINE_COLOR := Color("1a1030")

@export var duration_mult := 1.0

var _mix: Dictionary = {}
var _cap := MAX_ENEMIES
var _left := 0.0
var _tween: Tween
var _intensity := 0.0
var _lowpass: AudioEffectLowPassFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index("Music"), 0)

# Población evolutiva de enemigos (HU-20)
var population_history: Array = []
var active_lineage: Array = []

@onready var music: AudioStreamPlayer = $"../Music"
@onready var enemies: Node = $"../Enemies"
@onready var player: Node2D = $"../Player"
@onready var banner: Label = $UI/Banner
@onready var clock: Label = $UI/Clock
@onready var fade: ColorRect = $Cover/Fade
@onready var chapter: Label = $Cover/Chapter
@onready var ambient: CanvasModulate = $"../Ambient"
@onready var floor_layer: TileMapLayer = $"../Floor"
@onready var puddles: Node = $"../OilPuddles"
@onready var decor: Node = $"../DecorObstacles"
@onready var barrels: Node = $"../Barrels"
@onready var right_wall: CollisionShape2D = $"../Walls/Right"

var _hold: Tween

func _ready() -> void:
	_style(banner, BANNER_SIZE, BANNER_OUTLINE)
	_style(clock, CLOCK_SIZE, CLOCK_OUTLINE)
	_style(chapter, CHAPTER_SIZE, CHAPTER_OUTLINE)
	banner.pivot_offset = banner.get_viewport_rect().size / 2.0
	banner.modulate.a = 0.0
	clock.hide()
	_run()

func _process(delta: float) -> void:
	tick.emit(delta)
	# Música adaptativa: con más enemigos vivos se abre el filtro y acelera un poco.
	var t := clampf(float(enemies.get_child_count()) / _cap, 0.0, 1.0)
	_intensity = lerpf(_intensity, t, minf(1.0, MUSIC_SMOOTH * delta))
	music.pitch_scale = lerpf(1.0, MUSIC_MAX_PITCH, _intensity)
	_lowpass.cutoff_hz = lerpf(MUSIC_MIN_CUTOFF, MUSIC_MAX_CUTOFF, _intensity * _intensity)

func _unhandled_input(event: InputEvent) -> void:
	# Solo Enter: Espacio es dash y el click dispara.
	if _hold and _hold.is_valid() and event is InputEventKey and event.pressed and event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_hold.custom_step(CHAPTER_HOLD)

func _wait(t: float) -> void:
	var tw := create_tween()
	tw.tween_interval(t)
	await tw.finished

func _style(l: Label, size: int, outline: int) -> void:
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", AMBER)
	l.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	l.add_theme_constant_override("outline_size", outline)

func _run() -> void:
	for i in WAVES.size():
		await _play(i)
	all_waves_cleared.emit()
	_show("¡SOBREVIVISTE!", AMBER)

func _fade_to(a: float, node: CanvasItem = fade) -> void:
	var tw := create_tween()
	tw.tween_property(node, "modulate:a", a, FADE_TIME)
	await tw.finished

func _chapter(i: int) -> void:
	var z: Dictionary = ZONES[i]
	await _fade_to(1.0)
	if i > 0:
		player.global_position = ENTRY_POS
		player.velocity = Vector2.ZERO
		right_wall.set_deferred("disabled", false)
	_apply_zone(i)
	chapter.text = "%s\n\n%s" % [z.name, z.story]
	var tw_in := create_tween()
	tw_in.tween_property(chapter, "modulate:a", 1.0, CHAPTER_IN)
	_hold = create_tween()
	_hold.tween_interval(CHAPTER_HOLD)
	await _hold.finished
	tw_in.kill()
	chapter.modulate.a = 0.0
	await _fade_to(0.0)

func _apply_zone(i: int) -> void:
	var z: Dictionary = ZONES[i]
	ambient.color = z.tint
	floor_layer.paint(z.floor_seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = z.layout_seed
	# Tuberías y barreras se quedan fijas (pegadas a paredes / simétricas); solo se mueven las pilas de chatarra
	var taken: Array[Vector2] = []
	var piles: Array[Node] = []
	for n in decor.get_children():
		if n.name.begins_with("Scrap"):
			piles.append(n)
		else:
			taken.append(n.position)
	for n in puddles.get_children() + piles:
		n.position = _spot(rng, taken)
	# Los barriles explotados se liberaron: se reinstancian los 8
	for b in barrels.get_children():
		barrels.remove_child(b)
		b.queue_free()
	for n in BARREL_COUNT:
		var b := BARREL.instantiate()
		b.position = _spot(rng, taken)
		barrels.add_child(b)

func _spot(rng: RandomNumberGenerator, taken: Array[Vector2]) -> Vector2:
	var p := Vector2.ZERO
	for _t in SPOT_TRIES:
		p = Vector2(rng.randf_range(SPOT_MARGIN, ARENA.x - SPOT_MARGIN), rng.randf_range(SPOT_MARGIN, ARENA.y - SPOT_MARGIN))
		if p.distance_to(player.global_position) >= SPOT_PLAYER_CLEAR and taken.all(func(q: Vector2) -> bool: return q.distance_to(p) >= SPOT_GAP):
			break
	taken.append(p)
	return p

func compute_early_bonus(remaining_seconds: float) -> int:
	if remaining_seconds <= 0.0:
		return 0
	return maxi(1, ceili(remaining_seconds * EARLY_BONUS_PER_SEC))

func _play(i: int) -> void:
	await _chapter(i)
	var w: Dictionary = WAVES[i]
	_mix.clear()
	for path in w.mix:
		_mix[load(path)] = w.mix[path]
	_cap = maxi(4, int(round(float(w.cap) * LevelConfig.spawn_cap_mult())))
	var spawn_interval: float = w.interval * LevelConfig.spawn_interval_mult()
	_left = w.time * duration_mult
	var spawn_left: float = w.get("spawn_time", w.time * 0.7) * duration_mult
	var spawning_done := false
	var cleared_early := false
	var last_warn_sec := -1
	wave_started.emit(i + 1)
	_show("OLEADA %d · %s\n¡SOBREVIVE!" % [i + 1, LevelConfig.info().short], ORANGE)
	Sfx.play("wave_start")
	clock.add_theme_color_override("font_color", AMBER)
	clock.scale = Vector2.ONE
	clock.text = "%ds" % ceili(_left)
	clock.show()
	var acc := 0.0
	while _left > 0.0:
		var dt: float = await tick
		_left -= dt
		spawn_left -= dt
		var sec := ceili(maxf(_left, 0.0))
		clock.text = "%ds" % sec
		if _left <= WARN_LAST_SECONDS and _left > 0.0 and sec != last_warn_sec:
			last_warn_sec = sec
			clock.add_theme_color_override("font_color", RED_WARN)
			Sfx.play("beep", Vector2.INF, 1.0 + (5 - sec) * 0.08)
			clock.pivot_offset = clock.size * 0.5
			clock.scale = Vector2(1.25, 1.25)
			create_tween().tween_property(clock, "scale", Vector2.ONE, 0.25)
		if spawn_left > 0.0:
			acc += dt
			if acc >= spawn_interval:
				acc = 0.0
				for n in w.burst:
					_spawn(i + 1)
		else:
			spawning_done = true
		if spawning_done and enemies.get_child_count() == 0 and get_tree().get_nodes_in_group("spawn_warning").is_empty():
			cleared_early = true
			break
	clock.hide()
	for s in get_tree().get_nodes_in_group("spawn_warning"):
		s.queue_free()

	var bonus := 0
	if cleared_early and _left > 0.0:
		bonus = compute_early_bonus(_left)
		if is_instance_valid(player) and player.has_method("add_scrap"):
			player.add_scrap(bonus)

	# En la oleada 5, aparece el jefe final: La Máquina Gigante (Recicladora)
	if i == WAVES.size() - 1:
		await _spawn_boss_encounter()

	if i < WAVES.size() - 1:
		_show("¡OLEADA LIMPIA!\n+%d TORNILLOS" % bonus if bonus > 0 else "¡OLEADA SUPERADA!", AMBER)
	else:
		_show("¡JEFE DERROTADO!", AMBER)
	Sfx.play("wave_clear")
	for e in enemies.get_children():
		if is_instance_valid(e) and e.has_method("sweep"):
			e.sweep()
		await _wait(CHAIN_DELAY)
	
	# Entre oleadas se seleccionan los más aptos de la oleada actual, se cruzan y mutan
	_evolve_population()
	
	wave_cleared.emit(i + 1)
	if i < WAVES.size() - 1:
		get_tree().call_group("scrap", "attract")
		await _wait(SCRAP_PULL_TIME)
		var workshop := WORKSHOP.instantiate()
		workshop.player = player
		workshop.wave = i + 1
		add_child(workshop)
		await workshop.closed
		await _exit_gate()

func _exit_gate() -> void:
	right_wall.set_deferred("disabled", true)
	if _tween:
		_tween.kill()
	banner.text = "SIGUE A NORA →"
	banner.add_theme_color_override("font_color", AMBER)
	banner.scale = Vector2.ONE
	_tween = create_tween().set_loops()
	_tween.tween_property(banner, "modulate:a", 1.0, EXIT_BLINK)
	_tween.tween_property(banner, "modulate:a", 0.3, EXIT_BLINK)
	while is_instance_valid(player) and player.is_in_group("player") and player.global_position.x < EXIT_X:
		await tick
	_tween.kill()
	banner.modulate.a = 0.0

func _evolve_population() -> void:
	if population_history.is_empty():
		return
	# Generar nuevo linaje cruzando y mutando a los más aptos
	var next_generation: Array = []
	for n in 12: # pool de genomas evolucionados para la siguiente oleada
		var child_genome := EnemyGenetics.select_and_breed(population_history)
		next_generation.append(child_genome)
	active_lineage = next_generation
	population_history.clear()

func _spawn_boss_encounter() -> void:
	# Limpiar enemigos menores de la arena antes del enfrentamiento
	for e in enemies.get_children():
		if is_instance_valid(e) and e.has_method("sweep"):
			e.sweep()
	await _wait(1.0)
	
	_show("¡ALERTA: LA RECICLADORA!", Color("FF394D"))
	Sfx.play("defeat")
	Juice.shake(6.0)
	await _wait(2.0)
	
	var boss_scene: PackedScene = load(RECICLADORA)
	var boss: Recicladora = boss_scene.instantiate()
	# Lejos del jugador: aparecer encima de él quitaba vida por contacto al instante
	boss.global_position = Vector2(ARENA.x / 2.0, 160.0 if player.global_position.y > ARENA.y / 2.0 else ARENA.y - 160.0)
	enemies.add_child(boss)
	
	# Esperar resolución de la decisión del jefe (destruir, liberar, reventar o tercer camino)
	var resolution: String = await boss.decision_resolved
	match resolution:
		"destruir":
			_show("¡NÚCLEO DESTRUIDO!", Color("FF8A36"))
		"liberar":
			_show("¡RECICLADORA LIBERADA!", Color("36D9FF"))
		"tercer_camino_nora":
			_show("¡RADIO DE NORA RECUPERADA!", Color("B66CFF"))
		"reventar":
			_show("¡EL NÚCLEO EXPLOTÓ!", Color("FF394D"))
	await _wait(2.5)

func _spawn(wave: int) -> void:
	if enemies.get_child_count() + get_tree().get_nodes_in_group("spawn_warning").size() >= _cap:
		return
	var scene: PackedScene = _pick()
	var interior := scene.resource_path in INTERIOR
	var pos := _interior_point() if interior else _perimeter_point()
	var tries := SPAWN_TRIES
	while not interior and pos.distance_to(player.global_position) < MIN_DIST and tries > 0:
		pos = _perimeter_point()
		tries -= 1
	if not interior and pos.distance_to(player.global_position) < MIN_DIST:
		return
	var e := scene.instantiate()
	if e is EnemyBase:
		if not active_lineage.is_empty():
			# Asignar genoma evolucionado
			e.genome = active_lineage.pick_random().duplicate(true)
		elif wave > 1:
			e.genome = EnemyGenetics.mutate(EnemyGenetics.create_default_genome())
		
		# Conectar registro de aptitud al morir
		e.fitness_recorded.connect(_on_enemy_fitness_recorded)

	if wave >= ELITE_FROM_WAVE and randf() < ELITE_CHANCE:
		e.elite = true
	var warn := WARNING.instantiate()
	warn.position = pos
	warn.enemy = e
	warn.parent = enemies
	add_child(warn)

func _on_enemy_fitness_recorded(data: Dictionary) -> void:
	population_history.append(data)

func _pick() -> PackedScene:
	var total := 0.0
	for s in _mix:
		total += _mix[s]
	var r := randf() * total
	for s in _mix:
		r -= _mix[s]
		if r <= 0.0:
			return s
	return _mix.keys()[0]

func _interior_point() -> Vector2:
	var p := Vector2.ZERO
	while p.distance_to(player.global_position) < INTERIOR_MIN_DIST:
		p = Vector2(randf_range(MARGIN, ARENA.x - MARGIN), randf_range(MARGIN, ARENA.y - MARGIN))
	return p

func _perimeter_point() -> Vector2:
	var t := randf()
	var w := ARENA.x - 2.0 * MARGIN
	var h := ARENA.y - 2.0 * MARGIN
	var d := t * 2.0 * (w + h)
	if d < w:
		return Vector2(MARGIN + d, MARGIN)
	d -= w
	if d < h:
		return Vector2(ARENA.x - MARGIN, MARGIN + d)
	d -= h
	if d < w:
		return Vector2(ARENA.x - MARGIN - d, ARENA.y - MARGIN)
	return Vector2(MARGIN, ARENA.y - MARGIN - (d - w))

func _show(text: String, color: Color) -> void:
	if _tween:
		_tween.kill()
	banner.text = text
	banner.add_theme_color_override("font_color", color)
	banner.scale = Vector2.ONE * BANNER_START_SCALE
	banner.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(banner, "scale", Vector2.ONE, BANNER_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(banner, "modulate:a", 1.0, BANNER_IN)
	_tween.tween_interval(BANNER_HOLD)
	_tween.tween_property(banner, "modulate:a", 0.0, BANNER_OUT)
