extends Node2D

const CLOUD := preload("res://game/parts/chimney/smoke_cloud.tscn")
const INTERVAL := 0.55
const MAX_CLOUDS := 10
const SPAWN_OFFSET := Vector2(0, -6)

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D

var _timer := 0.2
var _clouds: Array = []

func _process(delta: float) -> void:
	if not player or not is_instance_valid(player) or player.hp <= 0:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = INTERVAL
		_spawn_cloud()

func _spawn_cloud() -> void:
	_clouds = _clouds.filter(func(c): return is_instance_valid(c))
	if _clouds.size() >= MAX_CLOUDS:
		_clouds.pop_front().queue_free()
	var c := CLOUD.instantiate()
	c.global_position = player.global_position + SPAWN_OFFSET
	get_tree().current_scene.add_child.call_deferred(c)
	_clouds.append(c)
