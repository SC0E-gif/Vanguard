extends Control

func _ready() -> void:
	$MenuButtons/BtnPlay.pressed.connect(_on_btn_play_pressed)
	$MenuButtons/BtnSummon.pressed.connect(_on_btn_summon_pressed)
	$MenuButtons/BtnRoster.pressed.connect(_on_btn_roster_pressed)

	PlayerManager.player_data.essence = 100000
	PlayerManager.save_player_data()

func _on_btn_play_pressed():
	print("play button pressed")
	get_tree().change_scene_to_file("res://scenes/UI/hero_select.tscn")

func _on_btn_summon_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")

func _on_btn_roster_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/roster.tscn")
