extends CharacterBody2D
class_name Enemy

@export var data: EnemyData

var hp: int
var step_timer: float = 0.0
var is_stepping: bool = false
var wobble_offset: float = 0.0
var time_alive: float = 0.0
var individual_speed_multiplier: float = 1.0
var step_phase_offset: float = 0.0 
var step_side: int = 1
var is_dead: bool = false

func _ready():
	$ColorRect.color = data.color
	hp = data.hp
	add_to_group("enemies")
	
	step_phase_offset = randf() * data.step_interval
	step_timer = step_phase_offset
	step_side = 1 if randf() > 0.5 else -1
	
	individual_speed_multiplier = randf_range(0.9, 1.1)

func _physics_process(delta):
	step_timer += delta
	time_alive += delta
	
	if step_timer >= data.step_interval * individual_speed_multiplier:
		step_timer = 0.0
		var sway = randf_range(0, data.lateral_wobble) * step_side
		step_side *= -1
		var tween = create_tween()
		tween.tween_property(self, "position",
			position + Vector2(sway, data.step_size * individual_speed_multiplier),
			data.step_interval * 0.6)
	else:
		velocity = Vector2(wobble_offset * 0.2, 0)
		move_and_slide()
	
	if position.y >= LevelManager.current_level.danger_line:
		SignalBus.enemy_reached_bottom.emit()
		LevelManager.lose_life()
		queue_free()

func take_damage(amount: int, hero_name: String):
	if is_dead:
		return false
	hp -= amount
	if hp <= 0:
		is_dead = true
		LevelManager.register_kill(hero_name)
		queue_free()
		return true
	else:
		$ColorRect.color = Color.RED
		return false
