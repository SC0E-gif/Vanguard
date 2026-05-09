class_name BossSpawner
extends Node2D

var current_wave_index: int = 0
var wave_timer: float = 0.0
var spawn_timer: float = 0.0
var current_wave: WaveData = null
var active: bool = false
var enemies_spawned: int = 0
var current_phase_data: PhaseData = null

func _load_wave(index: int):
	current_wave = current_phase_data.waves[index]
	wave_timer = 0.0
	spawn_timer = 0.0
	enemies_spawned = 0

func _process(delta):
	if not active or current_phase_data == null:
		return
	
	wave_timer += delta
	spawn_timer += delta
	
	if spawn_timer >= current_wave.spawn_interval:
		spawn_timer = 0.0
		spawn_enemy()
	
	var count_reached = enemies_spawned >= current_wave.enemy_count
	var time_reached = wave_timer >= current_wave.duration
	
	if count_reached or time_reached:
		current_wave_index = (current_wave_index + 1) % current_phase_data.waves.size()
		_load_wave(current_wave_index)

func spawn_enemy():
	if current_wave.enemy_types.is_empty():
		return

	var enemy_data: EnemyData = current_wave.enemy_types.pick_random()
	var x_pos: float = 0.0
	var y_pos: float = 0.0
	var boss = get_parent()

	var half_side_length = 30.0 * boss.data.size_mult
	var edge: int = randi_range(1,3)
	if edge == 1:
		x_pos = -half_side_length
		y_pos = randf_range(0, half_side_length)
	elif edge == 2:
		x_pos = half_side_length
		y_pos = randf_range(0, half_side_length)
	else: 
		x_pos = randf_range(-half_side_length, half_side_length)
		y_pos = half_side_length
	
	var spawn_world_pos = boss.to_global(Vector2(x_pos, y_pos))
	var enemy = LevelManager.enemy_scene.instantiate()
	enemy.data = enemy_data
	get_parent().get_parent().add_child(enemy)
	enemy.global_position = spawn_world_pos
	enemies_spawned += 1

func set_phase(phase_data: PhaseData):
	active = true
	current_phase_data = phase_data
	current_wave_index = 0
	_load_wave(0)
