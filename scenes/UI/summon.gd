extends Control

@onready var essence_tracker = $EssenceTracker
@onready var r_pity_tracker = $PityTrackers/RPityTracker
@onready var l_pity_tracker = $PityTrackers/LPityTracker

var player_data = PlayerManager.player_data

func _ready() -> void:
	essence_tracker.text = "Essence: " + str(player_data.essence)
	r_pity_tracker.text = "Pulls Since Rare: " + str(player_data.pulls_since_rare)
	l_pity_tracker.text = "Pulls Since Legendary: " + str(player_data.pulls_since_legendary)
	$BtnPull.pressed.connect(_on_btn_pull_pressed)
	$Btn10Pull.pressed.connect(_on_btn_10_pull_pressed)
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	PlayerManager.last_10_pull_results = []
	PlayerManager.last_pull_result = null
	
func _on_btn_pull_pressed():
	if PlayerManager.player_data.essence < 100:
		return
	else:
		PlayerManager.pull()
		get_tree().change_scene_to_file("res://scenes/UI/one_pull.tscn")

func _on_btn_10_pull_pressed():
	if PlayerManager.player_data.essence < 950:
		return
	else:
		PlayerManager.pull_ten()
		get_tree().change_scene_to_file("res://scenes/UI/ten_pull.tscn")

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/main_menu.tscn")
