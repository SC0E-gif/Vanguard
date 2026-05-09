extends Node2D

var active: bool = false
var current_hero_data: HeroData = null

func _ready():
	visible = false

func arm(hero_data: HeroData):
	current_hero_data = hero_data
	active = true
	visible = true
	queue_redraw()

func disarm():
	current_hero_data = null
	active = false
	visible = false
	queue_redraw()

func _process(_delta):
	if not active:
		return
	global_position = get_global_mouse_position()
	queue_redraw()

func _input(event):
	if not active:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			var danger_line = LevelManager.current_level.danger_line
			if global_position.y > danger_line:
				SignalBus.attack_cancelled.emit(current_hero_data)
				disarm()
			else:
				SignalBus.attack_confirmed.emit(current_hero_data, global_position)
				disarm()

func _draw():
	if current_hero_data == null:
		return
	
	var hero_color = current_hero_data.color
	var is_cancelled = global_position.y > LevelManager.current_level.danger_line
	var fill_color = Color(.5, .5, .5, .6) if is_cancelled else Color(hero_color.r, hero_color.g, hero_color.b, 0.6)
	var line_color = Color(.5, .5, .5) if is_cancelled else hero_color
	
	if current_hero_data.polygon_points.size() > 0:
		draw_polygon(current_hero_data.polygon_points, [fill_color])
		draw_polyline(current_hero_data.polygon_points, line_color, 1.0, true)
	else:
		for shape_data in current_hero_data.collision_rects:
			if shape_data.is_circle:
				draw_circle(shape_data.offset, shape_data.size.x / 2.0, fill_color)
				draw_arc(shape_data.offset, shape_data.size.x / 2.0, 0, TAU, 32, line_color, 1.0)
			elif shape_data.polygon_points.size() > 0:
				draw_polygon(shape_data.polygon_points, [fill_color])
				draw_polyline(shape_data.polygon_points, line_color, 1.0, true)
			else: #its a rectangle
				var rect = Rect2(
					shape_data.offset - shape_data.size / 2.0,
					shape_data.size
				)
				draw_set_transform(rect.get_center(), deg_to_rad(shape_data.rotation_degrees))
				draw_rect(Rect2(-shape_data.size / 2, shape_data.size), fill_color, true)
				draw_rect(Rect2(-shape_data.size / 2, shape_data.size), line_color, false)
				draw_set_transform(Vector2.ZERO, 0)
