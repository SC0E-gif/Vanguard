extends Control

var collection = PlayerManager.player_data.collection

@export var hero_card: PackedScene

@onready var hero_registry = PlayerManager.hero_registry

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	var sorted_heroes = PlayerManager.get_sorted_heroes()

	for hero_data in sorted_heroes:
		var card = hero_card.instantiate()
		card.setup(hero_data, 40)
		if not collection[hero_data.hero_id]["unlocked"]:
			card.modulate = Color(.4, .4, .4)
		else:
			card.pressed.connect(_on_card_pressed.bind(hero_data))
		$CenterContainer/ScrollContainer/GridContainer.add_child(card)

func _on_card_pressed(hero_data: HeroData):
	PlayerManager.roster_selected_hero = hero_data
	PlayerManager.save_player_data()
	get_tree().change_scene_to_file("res://scenes/UI/hero_profile.tscn")

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/main_menu.tscn")
