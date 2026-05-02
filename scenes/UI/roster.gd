extends Control


func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)

func _on_btn_back_pressed():
	get_tree().change_scene_to_file("res://scenes/UI/main_menu.tscn")
