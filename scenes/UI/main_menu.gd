#HOW TO GIT COMMIT:
#git add .
#git commit -m "what you did"
#git push

extends Control

func _ready() -> void:	
	$MenuButtons/BtnPlay.pressed.connect(_on_btn_play_pressed)
	$MenuButtons/BtnSummon.pressed.connect(_on_btn_summon_pressed)
	$MenuButtons/BtnRoster.pressed.connect(_on_btn_roster_pressed)

func _on_btn_play_pressed():
	print("play button pressed")
	get_tree().change_scene_to_file("res://scenes/UI/level_select.tscn")

func _on_btn_summon_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/summon.tscn")

func _on_btn_roster_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/roster.tscn")
