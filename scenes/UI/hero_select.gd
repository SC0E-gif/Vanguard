extends Control

var unlocked_heroes: Array[HeroData] = []
var collection = PlayerManager.player_data.collection
var selected_heroes: Array[HeroData] = []

@export var hero_card: PackedScene

@onready var hero_registry = PlayerManager.hero_registry
@onready var btn_play = $BtnPlay

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	$BtnPlay.pressed.connect(_on_btn_play_pressed)
	
	for hero_id in collection:
		if collection[hero_id]["unlocked"]:
			var hero_data = hero_registry.get_hero_data(hero_id)
			if hero_data:
				unlocked_heroes.append(hero_data)
	
	for hero_data in unlocked_heroes:
		var card = hero_card.instantiate()
		card.setup(hero_data, 40)
		card.toggled.connect(_on_card_toggled.bind(card, hero_data))
		$CenterContainer/ScrollContainer/GridContainer.add_child(card)

func _process(_delta):
	if selected_heroes.size() == 3:
		btn_play.disabled = false

func _on_card_toggled(is_pressed: bool, card: Button, hero_data: HeroData):
	if is_pressed:
		if selected_heroes.size() >= 3:
			card.set_pressed_no_signal(true)
			return
		selected_heroes.append(hero_data)
		card.modulate = Color(1.5, 1.5, 0.5) 
	else:
		selected_heroes.erase(hero_data)
		card.modulate = Color.WHITE
	print(selected_heroes)

func _on_btn_play_pressed():
	PlayerManager.selected_heroes = selected_heroes
	get_tree().change_scene_to_file("res://scenes/UI/battle.tscn")

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/main_menu.tscn")
