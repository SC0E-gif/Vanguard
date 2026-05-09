extends CharacterBody2D
class_name Boss

@export var data: BossData

var hp: int
var step_timer: float = 0.0
var is_stepping: bool = false
var wobble_offset: float = 0.0
var time_alive: float = 0.0
var step_interval: float = 1.0
var step_side: int = 1
var is_dead: bool = false
var spawn_timer: float = 0.0
var current_phase: int = 0
var step_size: float = 0.0
var lateral_wobble: float = 0.0

func _ready():
	hp = data.hp
	$CollisionShape2D.scale = Vector2(data.size_mult, data.size_mult)
	$ColorRect.scale = Vector2(data.size_mult, data.size_mult)
	var half = 30.0 * data.size_mult
	$ColorRect.position = Vector2(-half, -half)
	$AnimatedSprite2D.sprite_frames = data.sprite_frames
	$AnimatedSprite2D.play("default")
	$HealthBar/Background.size.x = 60.0 * data.size_mult
	$HealthBar.position = Vector2(-half, -half -30)
	$HealthBar.update(hp, data.max_hp)
	add_to_group("enemies")
	step_side = 1 if randf() > 0.5 else -1
	
	enter_phase(current_phase)

func _physics_process(delta):
	step_timer += delta
	spawn_timer += delta
	time_alive += delta

	if step_timer >= step_interval:
		step_timer = 0.0
		var sway = randf_range(0, data.phases[current_phase].lateral_wobble) * step_side
		step_side *= -1
		var tween = create_tween()
		tween.tween_property(self, "position",
			position + Vector2(sway, data.phases[current_phase].step_size),
			data.phases[current_phase].step_interval * 0.6)
	
	if position.y >= LevelManager.current_level.danger_line:
		SignalBus.enemy_reached_bottom.emit()
		for i in LevelManager.lives_remaining:
			LevelManager.lose_life()
		queue_free()

func take_damage(amount: int, hero_name: String):
	if is_dead:
		return false
	hp -= amount
	$HealthBar.update(hp, data.max_hp)
	if hp <= 0:
		is_dead = true
		remove_from_group("enemies")
		LevelManager.register_kill(hero_name)
		queue_free()
		return true
	else:
		if current_phase +1 < data.phases.size():
			if (float(hp) / float(data.max_hp)) <= data.phases[current_phase +1].hp_threshold:
				enter_phase(current_phase +1)
		return false

func enter_phase(index):
	$BossSpawner.set_phase(data.phases[index])
	current_phase = index
	$ColorRect.color = data.phases[index].phase_visuals
	step_size = data.phases[index].step_size
	step_interval = data.phases[index].step_interval
	lateral_wobble = data.phases[index].lateral_wobble
	step_timer = 0.0
	spawn_timer = 0.0 
	
