class_name WaveData
extends Resource

@export var enemy_types: Array[EnemyData] = []
@export var enemy_count: int = 5
@export var spawn_interval: float = 1.5
@export var lane_count: int = 5
@export var duration: float = 30.0
@export var boss_scene: PackedScene
@export var boss_data: BossData
