extends Node2D

func _draw():
	if LevelManager.current_level == null:
		return
	var width = LevelManager.current_level.battlefield_width
	var height = LevelManager.current_level.danger_line
	draw_line(
		Vector2(0, height),
		Vector2(width, height),
		LevelManager.current_level.danger_line_color,
		2.0
	)
