extends Control

var pulled_hero : HeroData = null

@export var result_scene : PackedScene

func _ready() -> void:
	pulled_hero = PlayerManager.last_pull_result
	$BtnBack.pressed.connect(_on_btn_back_pressed)

	var result = result_scene.instantiate()
	result.setup(pulled_hero)
	$CenterContainer.add_child(result)

	PlayerManager.last_pull_result = null

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")
