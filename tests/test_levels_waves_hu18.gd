extends Node

func _ready() -> void:
	print("--- INICIANDO TEST HU-18, FIN DE OLEADA HÍBRIDO Y NIVELES ---")

	# 1. HU-18: Generador procedural de piezas
	var leg := PartGenerator.make(Part.ARM, PartGenerator.LEGENDARY, 4)
	assert(leg.slot == Part.ARM, "Ranura debe ser ARM")
	assert(leg.rarity == PartGenerator.LEGENDARY, "Rareza debe ser LEGENDARY")
	assert(leg.material >= 0, "Debe tener material asignado")
	assert(leg.texture != null, "Debe tener textura base")
	assert(" de " in leg.name, "El nombre debe generarse desde forma y material")
	assert(leg.effects.size() >= 1 and leg.effects.size() <= 2, "Legendaria debe permitir 1-2 efectos combinables")
	var mat := PartGenerator.material_for(leg, float(leg.frames()))
	assert(mat is ShaderMaterial, "Debe generar ShaderMaterial de paleta")
	var spr := Sprite2D.new()
	PartGenerator.dress(spr, leg)
	assert(spr.get_child_count() == leg.accessories.size(), "Los accesorios deben armarse como capas")
	spr.free()
	print("[PASS] Test 1: HU-18 Generador procedural (genoma, capas, shader, nombre y efectos).")

	# 2. Balance y fin de oleada híbrido
	var main := preload("res://game/level/main.tscn").instantiate()
	add_child(main)
	var waves := main.get_node("Waves")
	assert(waves.WAVES.size() == 5, "Deben existir 5 oleadas")
	for idx in waves.WAVES.size():
		var w: Dictionary = waves.WAVES[idx]
		assert(w.has("spawn_time") and w.spawn_time < w.time, "Oleada %d debe tener ventana tras último spawn" % (idx + 1))
	assert(waves.compute_early_bonus(0.0) == 0, "Sin tiempo sobrante no hay bonus")
	assert(waves.compute_early_bonus(10.0) > waves.compute_early_bonus(4.0), "Bonus proporcional al tiempo sobrante")
	assert(waves.CLOCK_SIZE >= 24, "Reloj debe ser más visible (>= 24)")
	assert(waves.WARN_LAST_SECONDS == 5.0, "Aviso en los últimos 5 s")
	print("[PASS] Test 2: Balance de oleadas, ventana post-spawn, bonus y reloj 5 s.")

	# 3. Niveles y dificultad (Difícil = dificultad original 1.0x)
	LevelConfig.set_level(LevelConfig.Level.HARD)
	assert(is_equal_approx(LevelConfig.enemy_hp_mult(), 1.0), "Difícil debe tener 1.0x HP enemigo")
	assert(is_equal_approx(LevelConfig.enemy_speed_mult(), 1.0), "Difícil debe tener 1.0x velocidad enemigo")
	assert(is_equal_approx(LevelConfig.spawn_interval_mult(), 1.0), "Difícil debe tener 1.0x intervalo spawn")
	assert(is_equal_approx(LevelConfig.spawn_cap_mult(), 1.0), "Difícil debe tener 1.0x cap spawn")
	assert(LevelConfig.player_hp_bonus() == 0, "Difícil no da vida extra")
	assert(is_equal_approx(LevelConfig.boss_hp_mult(), 1.0), "Difícil debe tener 1.0x HP jefe")

	LevelConfig.set_level(LevelConfig.Level.EASY)
	assert(LevelConfig.enemy_hp_mult() < LevelConfig.LEVELS[LevelConfig.Level.NORMAL].enemy_hp_mult, "Fácil más accesible que Normal")
	assert(LevelConfig.player_hp_bonus() > 0, "Fácil otorga vida extra al jugador")

	var enemy_easy := preload("res://game/enemies/oxidado/oxidado.tscn").instantiate()
	add_child(enemy_easy)
	var hp_easy: int = enemy_easy.hp
	enemy_easy.queue_free()

	LevelConfig.set_level(LevelConfig.Level.HARD)
	var enemy_hard := preload("res://game/enemies/oxidado/oxidado.tscn").instantiate()
	add_child(enemy_hard)
	var hp_hard: int = enemy_hard.hp
	enemy_hard.queue_free()
	assert(hp_easy <= hp_hard, "Enemigo en Fácil debe tener <= HP que en Difícil")
	print("[PASS] Test 3: Configuraciones de nivel (Fácil / Normal / Difícil = original).")

	# 4. Selector de nivel en TitleScreen
	var title := preload("res://game/menu/title_screen.tscn").instantiate()
	add_child(title)
	assert(title._level_panel.visible == false, "El selector inicia oculto")
	title._on_play_pressed()
	assert(title._level_panel.visible == true, "Al pulsar Jugar se muestra el selector de nivel")
	assert(title._level_buttons.size() == 3, "Debe haber 3 niveles seleccionables")
	title._close_level_selector()
	assert(title._level_panel.visible == false, "Volver oculta el selector de nivel")
	print("[PASS] Test 4: Selector de nivel en pantalla de título funcional.")

	main.queue_free()
	title.queue_free()
	LevelConfig.set_level(LevelConfig.Level.HARD)
	print("--- TODOS LOS TESTS COMPLETADOS CON ÉXITO ---")
	get_tree().quit(0)
