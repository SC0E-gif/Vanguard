class_name EnemySpawner
extends Node2D

@export var enemy_scene: PackedScene

var current_wave_index: int = 0
var wave_timer: float = 0.0
var spawn_timer: float = 0.0
var current_wave: WaveData = null
var active: bool = false
var enemies_spawned: int = 0

func start():
	current_wave_index = 0
	active = true
	_load_wave(0)
	
func _load_wave(index: int):
	print("Loading wave: ", index)
	if LevelManager.current_level == null:
		return
	if index >= LevelManager.current_level.waves.size():
		_on_all_waves_complete()
		return
	current_wave = LevelManager.current_level.waves[index]
	wave_timer = 0.0
	spawn_timer = 0.0
	enemies_spawned = 0
	if current_wave.boss_data:
		spawn_boss()

func _process(delta):
	if not active or current_wave == null:
		return
	
	wave_timer += delta
	spawn_timer += delta
	
	if spawn_timer >= current_wave.spawn_interval:
		spawn_timer = 0.0
		spawn_enemy()
	
	var count_reached = enemies_spawned >= current_wave.enemy_count
	var time_reached = wave_timer >= current_wave.duration
	
	if count_reached or time_reached:
		current_wave_index += 1
		_load_wave(current_wave_index)

func spawn_enemy():
	if current_wave.enemy_types.is_empty():
		return

	var enemy_data: EnemyData = current_wave.enemy_types.pick_random()
	var lane_width: float = LevelManager.current_level.battlefield_width / current_wave.lane_count
	var lane_index: int = randi() % current_wave.lane_count
	var x_pos: float = randf_range(.9, 1.1) * (lane_index * lane_width + (lane_width / 2.0) )

	var enemy = enemy_scene.instantiate()
	enemy.position = Vector2 (x_pos, 0)
	enemy.data = enemy_data
	get_parent().add_child(enemy)
	enemies_spawned += 1

func _on_all_waves_complete():
	active = false
	SignalBus.all_waves_complete.emit()
	print("All waves complete!")
	
func spawn_boss():
	var boss = current_wave.boss_scene.instantiate()
	boss.data = current_wave.boss_data
	var lane_width = LevelManager.current_level.battlefield_width / current_wave.lane_count
	var lane_index = randi() % current_wave.lane_count
	var x_pos = lane_index * lane_width + lane_width / 2.0
	boss.position = Vector2 (x_pos, 30.0 * boss.data.size_mult)
	get_parent().add_child(boss)
