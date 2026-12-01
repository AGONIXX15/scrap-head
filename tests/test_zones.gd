extends Node

func _ready() -> void:
	print("--- INICIANDO TEST DE ZONAS POR OLEADA ---")
	var main = preload("res://game/level/main.tscn").instantiate()
	add_child(main)
	var waves = main.get_node("Waves")
	var player: Node2D = main.get_node("Player")
	assert(waves.ZONES.size() == waves.WAVES.size(), "Debe haber una zona por oleada")
	for i in waves.ZONES.size():
		waves._apply_zone(i)
		assert(main.get_node("Ambient").color == waves.ZONES[i].tint, "Zona %d: tinte aplicado" % i)
		var bs := get_tree().get_nodes_in_group("barrels")
		assert(bs.size() == 8, "Zona %d: deben existir 8 barriles" % i)
		for n in bs + main.get_node("OilPuddles").get_children() + main.get_node("DecorObstacles").get_children():
			assert(n.position.x > 0 and n.position.x < 1280 and n.position.y > 0 and n.position.y < 720, "Zona %d: %s fuera de la arena" % [i, n.name])
			if n.name.begins_with("Pipe") or n.name.begins_with("Barrier"):
				continue
			assert(n.position.distance_to(player.position) >= 120.0, "Zona %d: %s demasiado cerca del jugador" % [i, n.name])
		# explotar un barril: la siguiente zona debe volver a tener 8
		bs[0].explode()
		print("[PASS] Zona %d" % (i + 1))
	print("--- TODOS LOS TESTS DE ZONAS COMPLETADOS CON ÉXITO ---")
	get_tree().quit(0)
