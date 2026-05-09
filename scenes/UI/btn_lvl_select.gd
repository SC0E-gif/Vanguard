extends Button

func _ready() -> void:
	pass
	
func setup(level_data: LevelData, font_size: int = 30):
	$Name.text = level_data.name
	$Name.add_theme_font_size_override("font_size", font_size)
	$ColorRect.color = level_data.color
	$Background.texture = level_data.background
	$Border.texture = load("res://assets/blue_border.png")
	
	var stars = PlayerManager.player_data.level_progress[level_data.level_id]["stars"]
	var star_string = ""
	for i in 3:
		star_string += "★" if i < stars else "☆"
	$StarsLabel.text = star_string


@warning_ignore("unused_parameter")
func _on_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.
