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
	var fill_color = Color(.5, .5, .5, .4) if is_cancelled else Color(hero_color.r, hero_color.g, hero_color.b, 0.4)
	var line_color = Color(.5, .5, .5) if is_cancelled else hero_color
	
	if current_hero_data.polygon_points.size() > 0:
		draw_polygon(current_hero_data.polygon_points, [fill_color])
		draw_polyline(current_hero_data.polygon_points, line_color, 1.0, true)
	else:
		for rect_data in current_hero_data.collision_rects:
			var rect = Rect2(
				rect_data.offset - rect_data.size / 2.0,
				rect_data.size
			)
			draw_rect(rect, fill_color, true)
			draw_rect(rect, line_color, false)
