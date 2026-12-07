class_name LevelConfig

enum Level { EASY = 0, NORMAL = 1, HARD = 2 }

const LEVELS := {
	Level.EASY: {
		"name": "Nivel 1 · Fácil",
		"short": "FÁCIL",
		"desc": "Enemigos más lentos y frágiles (+2 vida inicial). Ideal para empezar.",
		"enemy_hp_mult": 0.65,
		"enemy_speed_mult": 0.8,
		"spawn_interval_mult": 1.35,
		"spawn_cap_mult": 0.65,
		"player_hp_bonus": 2,
		"boss_hp_mult": 0.65,
	},
	Level.NORMAL: {
		"name": "Nivel 2 · Normal",
		"short": "NORMAL",
		"desc": "Ritmo equilibrado (+1 vida inicial) para explorar piezas y fusiones.",
		"enemy_hp_mult": 0.8,
		"enemy_speed_mult": 0.9,
		"spawn_interval_mult": 1.15,
		"spawn_cap_mult": 0.8,
		"player_hp_bonus": 1,
		"boss_hp_mult": 0.8,
	},
	Level.HARD: {
		"name": "Nivel 3 · Difícil",
		"short": "DIFÍCIL",
		"desc": "Dificultad original completa. Enemigos al 100% y jefe sin concesiones.",
		"enemy_hp_mult": 1.0,
		"enemy_speed_mult": 1.0,
		"spawn_interval_mult": 1.0,
		"spawn_cap_mult": 1.0,
		"player_hp_bonus": 0,
		"boss_hp_mult": 1.0,
	},
}

static var current_level: int = Level.HARD

static func set_level(level: int) -> void:
	current_level = clampi(level, Level.EASY, Level.HARD)

static func info() -> Dictionary:
	return LEVELS.get(current_level, LEVELS[Level.HARD])

static func enemy_hp_mult() -> float:
	return float(info().enemy_hp_mult)

static func enemy_speed_mult() -> float:
	return float(info().enemy_speed_mult)

static func spawn_interval_mult() -> float:
	return float(info().spawn_interval_mult)

static func spawn_cap_mult() -> float:
	return float(info().spawn_cap_mult)

static func player_hp_bonus() -> int:
	return int(info().player_hp_bonus)

static func boss_hp_mult() -> float:
	return float(info().boss_hp_mult)
