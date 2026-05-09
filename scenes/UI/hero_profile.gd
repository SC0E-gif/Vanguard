extends Control

var hero_data : HeroData = null

func _ready() -> void:
	$BtnBack.pressed.connect(_on_btn_back_pressed)
	hero_data = PlayerManager.roster_selected_hero
	$Name.text = hero_data.name
	$Rarity.text = PlayerManager.RARITIES.keys()[hero_data.rarity]
	$Portrait.texture = hero_data.portrait
	$Cooldown.text = str(hero_data.cooldown)
	$Lore.text = hero_data.lore
	$ShapePreview.current_hero_data = hero_data
	$ShapePreview.scale_factor = 1.0
	$ShapePreview.transparency = .7
	$ShapePreview.line_color = hero_data.color
	$ShapePreview.queue_redraw()

func _on_btn_back_pressed():
	if PlayerManager.from_ten_pull:
		get_tree().change_scene_to_file("res://scenes/UI/ten_pull.tscn")
		PlayerManager.from_ten_pull = false
	elif PlayerManager.from_one_pull:
		get_tree().change_scene_to_file("res://scenes/UI/one_pull.tscn")
		PlayerManager.from_one_pull = false
	else:
		get_tree().change_scene_to_file("res://scenes/UI/roster.tscn")
