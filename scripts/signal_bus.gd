extends Node
#autoload SignalBus

@warning_ignore("unused_signal")
signal hero_activated(hero_data: HeroData)
@warning_ignore("unused_signal")
signal attack_confirmed(hero_data: HeroData, position: Vector2)
@warning_ignore("unused_signal")
signal enemy_reached_bottom()
@warning_ignore("unused_signal")
signal all_waves_complete()
@warning_ignore("unused_signal")
signal attack_cancelled()
@warning_ignore("unused_signal")
signal life_lost()
@warning_ignore("unused_signal")
signal game_over()
@warning_ignore("unused_signal")
signal kill_registered()
@warning_ignore("unused_signal")
signal attack_executed(hero_name: String, kills: int)
@warning_ignore("unused_signal")
signal level_complete
