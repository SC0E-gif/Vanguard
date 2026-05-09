extends Control

var pulled_heroes : Array[HeroData] = []

@export var result_scene : PackedScene

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	pulled_heroes = PlayerManager.last_10_pull_results
	
	for hero in pulled_heroes:
		var result = result_scene.instantiate()
		result.setup(hero, 40)
		result.pressed.connect(_on_btn_pressed.bind(hero))
		$CenterContainer/ScrollContainer/GridContainer.add_child(result)

	var legendary = _get_legendary_to_highlight()
	if legendary and not PlayerManager.pull_animation_played:
		PlayerManager.pull_animation_played = true
		$VideoStreamPlayer.visible = true
		$VideoStreamPlayer.stream = legendary.pull_animation
		$VideoStreamPlayer.play()
		$CenterContainer/ScrollContainer/GridContainer.visible = false
		$VideoStreamPlayer.finished.connect(_on_video_finished)
	else:
		$VideoStreamPlayer.visible = false

func _on_video_finished():
	$VideoStreamPlayer.visible = false
	$CenterContainer/ScrollContainer/GridContainer.visible = true

func _on_btn_pressed(hero: HeroData):
	PlayerManager.roster_selected_hero = hero
	PlayerManager.save_player_data()
	PlayerManager.from_ten_pull = true
	get_tree().change_scene_to_file("res://scenes/UI/hero_profile.tscn")

func _on_btn_back_pressed():
	PlayerManager.last_10_pull_results = []
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")

func _get_legendary_to_highlight() -> HeroData:
	for hero in pulled_heroes:
		if hero.rarity == PlayerManager.RARITIES.LEGENDARY and hero.pull_animation:
			return hero
	return null
