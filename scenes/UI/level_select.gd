extends Control

var level_progress = PlayerManager.player_data.level_progress
var selected_level: LevelData = null
var selected_card: Button = null
var displayed_levels: Array[LevelData] = []

@export var level_card: PackedScene

@onready var level_registry = PlayerManager.level_registry
@onready var btn_play = $BtnPlay

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	$BtnPlay.pressed.connect(_on_btn_play_pressed)
	
	for level_id in level_progress:
		var level_data = level_registry.get_level_data(level_id)
		if level_data:
			displayed_levels.append(level_data)
	
	for level_data in displayed_levels:
		var card = level_card.instantiate()
		card.setup(level_data, 30)
		card.toggled.connect(_on_card_toggled.bind(card, level_data))
		$CenterContainer/ScrollContainer/GridContainer.add_child(card)
		var is_unlocked = false
		if level_data.level_id == PlayerManager.LEVELS.LEVEL_1:
			is_unlocked = true
		else:
			is_unlocked = PlayerManager.player_data.level_progress[level_data.level_id -1]["beaten"]
		if not is_unlocked:
			card.disabled = true
			card.modulate = Color.DARK_GRAY
	selected_level = null

func _on_card_toggled(is_pressed: bool, card: Button, level_data: LevelData):
	if is_pressed:
		if selected_card:
			selected_card.set_pressed_no_signal(false)
			selected_card.modulate = Color.WHITE
		selected_level = level_data
		selected_card = card
		card.modulate = Color(1.5, 1.5, 0.5) 
		btn_play.disabled = false
	else:
		selected_level = null
		selected_card = null
		card.modulate = Color.WHITE
		btn_play.disabled = true

func _on_btn_play_pressed():
	PlayerManager.selected_level = selected_level
	get_tree().change_scene_to_file("res://scenes/UI/hero_select.tscn")

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/main_menu.tscn")
