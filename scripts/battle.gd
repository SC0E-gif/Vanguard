extends Node2D

@onready var attack_preview = $Battlefield/AttackPreview
@onready var enemy_spawner = $Battlefield/EnemySpawner
@onready var kills_label = $UILayer/UI/StatsDisplay/KillsLabel
@onready var lives_label = $UILayer/UI/StatsDisplay/LivesLabel
@onready var btn_1 = $UILayer/UI/CenterContainer/HeroRow/HeroButton
@onready var btn_2 = $UILayer/UI/CenterContainer/HeroRow/HeroButton2
@onready var btn_3 = $UILayer/UI/CenterContainer/HeroRow/HeroButton3
@export var attack_instance_scene: PackedScene
@export var level_data: LevelData

func _ready() -> void:
	LevelManager.current_level = level_data
	LevelManager.setup()
	$Battlefield.call_deferred("queue_redraw")
	SignalBus.hero_activated.connect(_on_hero_activated)
	SignalBus.attack_confirmed.connect(_on_attack_confirmed)
	SignalBus.enemy_reached_bottom.connect(_on_enemy_reached_bottom)
	SignalBus.all_waves_complete.connect(_on_all_waves_complete)
	SignalBus.life_lost.connect(_on_life_lost)
	SignalBus.kill_registered.connect(_on_kill_registered)
	SignalBus.game_over.connect(_on_game_over)
	
	btn_1.setup(PlayerManager.selected_heroes[0])
	btn_2.setup(PlayerManager.selected_heroes[1])
	btn_3.setup(PlayerManager.selected_heroes[2])
	
	_update_stats()
	enemy_spawner.start()

func _update_stats():
	lives_label.text = "Lives: " + str(LevelManager.lives_remaining)
	kills_label.text = "Kills: " + str(LevelManager.total_kills)

func _on_hero_activated(hero_data: HeroData):
	attack_preview.arm(hero_data)

func _on_attack_confirmed(hero_data: HeroData, pos: Vector2 = Vector2(416, 624)):
	var instance = attack_instance_scene.instantiate()
	$Battlefield.add_child(instance)
	instance.setup(hero_data, pos)
	
func _on_enemy_reached_bottom():
	return

func _on_all_waves_complete():
	var remaining = get_tree().get_nodes_in_group("enemies")
	if remaining.is_empty():
		print("PERFECT CLEAR!")
	else:
		print("WAVES COMPLETE", remaining.size(), " enemies remaining")

func _on_life_lost(lives_remaining: int):
	lives_label.text = "Lives: " + str(LevelManager.lives_remaining)

func _on_kill_registered(total_kills: int):
	kills_label.text = "Kills: " + str(LevelManager.total_kills)
	
func _on_game_over():
	print("GAME OVER")
	get_tree().paused = true
