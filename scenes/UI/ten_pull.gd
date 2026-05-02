extends Control

var pulled_heroes : Array[HeroData] = []

@export var result_scene : PackedScene

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	pulled_heroes = PlayerManager.last_10_pull_results
	
	for hero in pulled_heroes:
		var result = result_scene.instantiate()
		result.setup(hero, 40)
		$CenterContainer/ScrollContainer/GridContainer.add_child(result)

	PlayerManager.last_10_pull_results = []

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")
