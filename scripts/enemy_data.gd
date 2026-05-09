class_name EnemyData
extends Resource

@export var max_hp: int = 1
@export var hp: int = 1
@export var step_size: float = 40.0
@export var step_interval: float = 1.25
@export var lateral_wobble: float = 20.0
@export var hp_visuals: Array[Color] = [Color.RED]
@export var splits_into: EnemyData = null
@export var split_count: int = 0
@export var sprite_frames: SpriteFrames
