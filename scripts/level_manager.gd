#autoload LevelManager
extends Node

var current_level: LevelData = null
var lives_remaining: int = 0
var total_kills: int = 0
var kills_per_hero: Dictionary = {}
var highest_kills = [null, 0]
var highest_multi_kill = [null, 0]
var level_won: bool = false
var all_waves_complete: bool = false
var enemy_scene: PackedScene = null

func _ready():
	enemy_scene = preload("res://scenes/enemies/enemy.tscn")
	current_level = PlayerManager.selected_level
	SignalBus.attack_executed.connect(_on_attack_executed)
	SignalBus.all_waves_complete.connect(_on_all_waves_complete)
	SignalBus.game_over.connect(_on_game_over)
	SignalBus.kill_registered.connect(_on_kill_registered)

func setup():
	current_level = PlayerManager.selected_level
	lives_remaining = current_level.lives
	total_kills = 0
	kills_per_hero = {}
	highest_multi_kill = [null, 0]
	level_won = false
	all_waves_complete = false

func lose_life():
	lives_remaining -= 1
	SignalBus.life_lost.emit(lives_remaining)
	if lives_remaining <= 0:
		SignalBus.game_over.emit()
	else:
		call_deferred("_check_win_condition")

func register_kill(hero_name: String):
	total_kills += 1
	if hero_name not in kills_per_hero:
		kills_per_hero[hero_name] = 0
	kills_per_hero[hero_name] += 1
	if kills_per_hero[hero_name] > highest_kills[1]:
		highest_kills = [hero_name, kills_per_hero[hero_name]]
	SignalBus.kill_registered.emit(total_kills)

func _on_attack_executed(hero_name, kills_this_attack):
	if kills_this_attack > highest_multi_kill[1]:
		highest_multi_kill = [hero_name, kills_this_attack]
		print(highest_multi_kill)
		print(kills_per_hero)

func _on_all_waves_complete():
	all_waves_complete = true

func _on_kill_registered(_hero_name):
	call_deferred("_check_win_condition")

func _check_win_condition():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var living_enemies = enemies.filter(func(e): return not e.is_dead)
	if all_waves_complete and living_enemies.is_empty():
		level_won = true
		SignalBus.level_complete.emit()
		get_tree().change_scene_to_file("res://scenes/UI/level_results.tscn")

func _on_game_over():
	level_won = false
	SignalBus.level_complete.emit()
	get_tree().change_scene_to_file("res://scenes/UI/level_results.tscn")
