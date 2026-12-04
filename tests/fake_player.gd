extends CharacterBody2D

var hp := 10

func take_damage(n: int) -> void:
	hp -= n
