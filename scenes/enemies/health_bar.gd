extends Node2D

func update(current_hp: int, max_hp: int):
	$Fill.size.x = ($Background.size.x) * (float(current_hp) / float(max_hp))
