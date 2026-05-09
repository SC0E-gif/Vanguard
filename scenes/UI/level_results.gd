extends Control

@onready var win_loss_label = $MarginContainer/VBoxContainer/LevelComplete
@onready var lives_label = $"MarginContainer/VBoxContainer/Lives Remaining"
@onready var kills_label = $MarginContainer/VBoxContainer/TotalKills
@onready var most_kills_label = $MarginContainer/VBoxContainer/MostKills
@onready var hightest_multi_label = $MarginContainer/VBoxContainer/HighestMulti
@onready var essence_label = $MarginContainer/VBoxContainer/EssenceEarned

var essence_earned = 0

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	essence_earned = (
		(LevelManager.total_kills * 7) +
		(LevelManager.lives_remaining * 40)
	)
	
	if LevelManager.level_won:
		win_loss_label.text = "SUCCESS"
		essence_earned += 250
	else:
		win_loss_label.text = "FAILURE"
	lives_label.text = "Lives Remaining: " + str(LevelManager.lives_remaining)
	kills_label.text = "Total Kills: " + str(LevelManager.total_kills)
	most_kills_label.text = "Most Kills: " + str(LevelManager.highest_kills[1]) + ", " + LevelManager.highest_kills[0]
	hightest_multi_label.text = "Highest Multi-Kill: " + str(LevelManager.highest_multi_kill[1]) + ", " + LevelManager.highest_multi_kill[0]
	essence_label.text = "Essence Earned: " + str(essence_earned)

	#update meta-progress
	var level_id = PlayerManager.selected_level.level_id
	var level_data = PlayerManager.level_registry.get_level_data(level_id)
	var progress = PlayerManager.player_data.level_progress[level_id]
	var stars_earned = level_data.get_stars(essence_earned)
	
	if LevelManager.level_won:
		progress["beaten"] = true
	else:
		stars_earned = 0
	if LevelManager.lives_remaining > progress["highest_lives"]:
		progress["highest_lives"] = LevelManager.lives_remaining
	if essence_earned > progress["best_essence"]:
		progress["best_essence"] = essence_earned
	if LevelManager.lives_remaining < 10 and stars_earned == 3:
		stars_earned = 2
	if stars_earned > progress["stars"]:
		progress["stars"] = stars_earned
	
	var star_string = ""
	for i in 3:
		star_string += "★" if i < stars_earned else "☆"
	$MarginContainer/VBoxContainer/StarsEarned.text = star_string
	
	PlayerManager.player_data.level_progress[level_id] = progress
	
	PlayerManager.player_data.essence += essence_earned
	
	PlayerManager.save_player_data()

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/level_select.tscn")
