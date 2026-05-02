#autoload LevelManager
extends Node

var current_level: LevelData = null
var lives_remaining: int = 0
var total_kills: int = 0
var kills_per_hero: Dictionary = {}

func setup():
	lives_remaining = current_level.lives

func lose_life():
	lives_remaining -= 1
	SignalBus.life_lost.emit(lives_remaining)
	if lives_remaining <= 0:
		SignalBus.game_over.emit()

func register_kill(hero_name: String):
	total_kills += 1
	if hero_name not in kills_per_hero:
		kills_per_hero[hero_name] = 0
	kills_per_hero[hero_name] += 1
	SignalBus.kill_registered.emit(total_kills)
