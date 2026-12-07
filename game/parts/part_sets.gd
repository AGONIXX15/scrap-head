class_name PartSets

const MIN_PIECES := 2

const SETS := {
	"blindaje": {
		"name": "Blindado",
		"color": Color("6898d4"),
		"ramp": ["121a28", "34507a", "6898d4", "d2ebff"],
		"stats": {"max_hp": 2},
		"desc": "+2 Vida máx.",
	},
	"asalto": {
		"name": "Asalto",
		"color": Color("ff7a1a"),
		"ramp": ["2b0e10", "8c261c", "e85a2a", "ffd27a"],
		"stats": {"damage": 1, "fire_rate": -0.04},
		"desc": "+1 Daño, +Cadencia",
	},
	"velocidad": {
		"name": "Veloz",
		"color": Color("36d99a"),
		"ramp": ["082422", "146e5e", "36d99a", "ccffea"],
		"stats": {"speed": 25.0, "fire_rate": -0.03},
		"desc": "+25 Vel., +Cadencia",
	},
	"taller": {
		"name": "Industrial",
		"color": Color("ffd64a"),
		"ramp": ["2a1d08", "7a5618", "d49a2a", "ffeb9c"],
		"stats": {"range": 60.0, "damage": 1},
		"desc": "+60 Alcance, +1 Daño",
	},
}

static var _paint_cache := {}

static func key_for(part: Part) -> String:
	if part == null:
		return ""
	if not part.set_id.is_empty() and SETS.has(part.set_id):
		return part.set_id
	if part.material >= 0 and part.material < PartGenerator.MATERIALS.size():
		return "mat_%d" % part.material
	return ""

static func info_for(key: String) -> Dictionary:
	if SETS.has(key):
		return SETS[key]
	if key.begins_with("mat_"):
		var idx := int(key.trim_prefix("mat_"))
		if idx >= 0 and idx < PartGenerator.MATERIALS.size():
			var m: Dictionary = PartGenerator.MATERIALS[idx]
			var bias: String = m.bias
			var bonus := {}
			var desc := ""
			match bias:
				"speed":
					bonus = {"speed": 20.0}
					desc = "+20 Vel."
				"max_hp":
					bonus = {"max_hp": 2}
					desc = "+2 Vida máx."
				"damage":
					bonus = {"damage": 1}
					desc = "+1 Daño"
				"fire_rate":
					bonus = {"fire_rate": -0.05}
					desc = "+Cadencia"
				"range":
					bonus = {"range": 60.0}
					desc = "+60 Alcance"
			return {
				"name": m.name,
				"color": Color(m.ramp[2]),
				"ramp": m.ramp,
				"stats": bonus,
				"desc": desc,
			}
	return {}

static func counts(parts: Dictionary) -> Dictionary:
	var out := {}
	for p in parts.values():
		if p is Part:
			var k := key_for(p)
			if not k.is_empty():
				out[k] = out.get(k, 0) + 1
	return out

static func active_sets(parts: Dictionary) -> Dictionary:
	var c := counts(parts)
	var out := {}
	for k in c:
		if c[k] >= MIN_PIECES:
			var info := info_for(k)
			if not info.is_empty():
				var entry := info.duplicate()
				entry["count"] = c[k]
				entry["key"] = k
				out[k] = entry
	return out

static func bonus_stat(parts: Dictionary, stat_key: String) -> float:
	var total := 0.0
	for s in active_sets(parts).values():
		total += float(s.stats.get(stat_key, 0.0))
	return total

static func primary_active(parts: Dictionary) -> Dictionary:
	var best := {}
	var best_count := 0
	for s in active_sets(parts).values():
		if s.count > best_count:
			best_count = s.count
			best = s
	return best

static func paint_material(key: String) -> ShaderMaterial:
	if key.is_empty():
		return null
	if not _paint_cache.has(key):
		var info := info_for(key)
		if info.is_empty():
			return null
		var m := ShaderMaterial.new()
		m.shader = PartGenerator.SHADER
		var ramp: Array = info.ramp
		for i in ramp.size():
			m.set_shader_parameter("c%d" % i, Color(ramp[i]))
		m.set_shader_parameter("split", false)
		_paint_cache[key] = m
	return _paint_cache[key]
