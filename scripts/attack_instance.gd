class_name AttackInstance
extends Node2D

var hero_data: HeroData
var enemies_hit: Array = []
var kills_this_attack: int = 0

func setup(data: HeroData, pos: Vector2):
	hero_data = data
	global_position = pos
	execute()

func execute():
	for shape_rect in hero_data.collision_rects:
		var rect = Rect2(
			global_position + shape_rect.offset - shape_rect.size / 2.0,
			shape_rect.size
		)
		_check_overlaps(rect, shape_rect)
	SignalBus.attack_executed.emit(hero_data.name, kills_this_attack)
	print(hero_data.name, " kills ", kills_this_attack, " enemies!")
	print("total kills: ", LevelManager.total_kills)
	queue_free()

func _check_overlaps(rect: Rect2, shape_rect: ShapeRect):
	var space = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()

	if shape_rect.is_circle:
		var shape = CircleShape2D.new()
		shape.radius = shape_rect.size.x / 2.0
		query.shape = shape
		query.transform = Transform2D(0, rect.get_center())
	elif shape_rect.polygon_points.size() > 0:
		var shape = ConvexPolygonShape2D.new()
		shape.points = shape_rect.polygon_points
		query.shape = shape
		query.transform = Transform2D(0, global_position)
	else:
		var shape = RectangleShape2D.new()
		shape.size = rect.size
		query.shape = shape
		query.transform = Transform2D(deg_to_rad(shape_rect.rotation_degrees), rect.get_center())
	
	query.collision_mask = 1
	
	var results = space.intersect_shape(query)
	for result in results:
		var body = result ["collider"]
		if body.is_in_group("enemies") and body not in enemies_hit:
			enemies_hit.append(body)
			var died = body.take_damage(hero_data.damage, hero_data.name)
			if died:
				kills_this_attack += 1
