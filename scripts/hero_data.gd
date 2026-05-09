class_name HeroData
extends Resource

@export var hero_id: PlayerManager.HEROES
@export var name: String = "hero"
@export var role: String = ""
@export var lore: String = ""
@export var color: Color = Color("blue")
@export var damage: int = 1
@export var cooldown: float = 2.0
@export var icon: Resource
@export var portrait: Resource
@export var collision_rects: Array[ShapeRect] = []
@export var polygon_points: PackedVector2Array
@export var rarity: PlayerManager.RARITIES
@export var pull_animation: VideoStream
