extends Control

@export var current_hero_data = HeroData

var scale_factor: float = 1.0 / 4.0
var transparency: float = 1.0
var line_color = Color.BLACK

func _draw() -> void:
	if current_hero_data == null:
		return

	var hero_color = current_hero_data.color
	var fill_color = Color(hero_color.r, hero_color.g, hero_color.b, transparency)
	var line_width : float = 3.0
	var transform = Transform2D.IDENTITY.scaled(Vector2(scale_factor, scale_factor))
	
	if current_hero_data.polygon_points.size() > 0:
		var scaled_points = transform * current_hero_data.polygon_points
		draw_polygon(scaled_points, [fill_color])
		draw_polyline(scaled_points, line_color, line_width, true)
	else:
		for shape_data in current_hero_data.collision_rects:
			if shape_data.is_circle:
				var scaled_size = shape_data.size * scale_factor
				var scaled_offset = shape_data.offset * scale_factor
				draw_circle(scaled_offset, scaled_size.x / 2.0, fill_color)
				draw_arc(scaled_offset, scaled_size.x / 2.0, 0, TAU, 32, line_color, line_width)
			elif shape_data.polygon_points.size() > 0:
				var scaled_points = transform * shape_data.polygon_points
				draw_polygon(scaled_points, [fill_color])
				draw_polyline(scaled_points, line_color, line_width, true)
			else: #its a rectangle
				var scaled_size = shape_data.size * scale_factor
				var scaled_offset = shape_data.offset * scale_factor
				var rect = Rect2(
					scaled_offset - scaled_size / 2.0,
					scaled_size
				)
				draw_set_transform(rect.get_center(), deg_to_rad(shape_data.rotation_degrees))
				draw_rect(Rect2(-scaled_size / 2, scaled_size), fill_color, true)
				draw_rect(Rect2(-scaled_size / 2, scaled_size), line_color, false, line_width)
				draw_set_transform(Vector2.ZERO, 0)
