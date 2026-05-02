class_name HeroButton
extends Button

#@export var hero_data: HeroData

var current_hero_data: HeroData = null
var cooldown_remaining: float = 0.0
var is_ready: bool = true

func setup(hero_data: HeroData):
	if hero_data == null:
		print("WARNING: HeroButton has no hero_data assigned!")
		return
	
	current_hero_data = hero_data
	
	icon = current_hero_data.icon
	SignalBus.attack_cancelled.connect(_on_attack_cancelled)
	start_cooldown()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not is_ready:
				return
			start_cooldown()
			SignalBus.hero_activated.emit(current_hero_data)

func _process(delta):
		if not is_ready:
			modulate = Color.DIM_GRAY
			cooldown_remaining -= delta
			text = str(snapped(cooldown_remaining, 0.1))
			if cooldown_remaining <= 0.0:
				modulate = Color.WHITE
				text = ""
				is_ready = true
				icon = current_hero_data.icon

func start_cooldown():
	is_ready = false
	cooldown_remaining = current_hero_data.cooldown

func _on_attack_cancelled(cancelled_hero_data: HeroData):
	if cancelled_hero_data != current_hero_data:
		return
	is_ready = true
	modulate = Color.WHITE
	cooldown_remaining = 0.0
	text = ""
