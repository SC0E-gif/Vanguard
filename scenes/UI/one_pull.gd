extends Control

var pulled_hero : HeroData = null
var result = null

@export var result_scene : PackedScene

func _ready() -> void:
	pulled_hero = PlayerManager.last_pull_result
	$BtnBack.pressed.connect(_on_btn_back_pressed)

	result = result_scene.instantiate()
	result.setup(pulled_hero)
	result.pressed.connect(_on_btn_pressed.bind(pulled_hero))
	$CenterContainer.add_child(result)

	if pulled_hero.rarity == PlayerManager.RARITIES.LEGENDARY and pulled_hero.pull_animation and not PlayerManager.pulled_animation_played:
		PlayerManager.pulled_animation_played = true
		$VideoStreamPlayer.visible = true
		$VideoStreamPlayer.stream = pulled_hero.pull_animation
		$VideoStreamPlayer.play()
		# hide the result card until video finishes
		result.visible = false
		$VideoStreamPlayer.finished.connect(_on_video_finished)
	else:
		$VideoStreamPlayer.visible = false

func _on_video_finished():
	result.visible = true
	$VideoStreamPlayer.visible = false

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")

func _on_btn_pressed(hero: HeroData):
	PlayerManager.roster_selected_hero = hero
	PlayerManager.save_player_data()
	PlayerManager.from_one_pull = true
	get_tree().change_scene_to_file("res://scenes/UI/hero_profile.tscn")
