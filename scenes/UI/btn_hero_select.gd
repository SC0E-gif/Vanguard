extends Button

func _ready() -> void:
	pass
	
func setup(hero_data: HeroData, font_size: int = 40):
	$Name.text = hero_data.name
	$Name.add_theme_font_size_override("font_size", font_size)
	$Portrait.texture = hero_data.portrait
	$ColorRect.color = hero_data.color
	$ShapePreview.current_hero_data = hero_data
	$ShapePreview.queue_redraw()
	if hero_data.rarity == 0:
		#$ColorRect.color = Color(0.143, 0.257, 0.544)
		$Border.texture = load("res://assets/blue_border.png")
	elif hero_data.rarity == 1:
		#$ColorRect.color = Color(0.32, 0.025, 0.37)
		$Border.texture = load("res://assets/purple_border.png")
	else: #legendary
		#$ColorRect.color = Color(0.374, 0.205, 0.386)
		$Border.texture = load("res://assets/gold_border.png")


@warning_ignore("unused_parameter")
func _on_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.
