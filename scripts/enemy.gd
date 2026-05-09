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
	$ColorRect.color = data.hp_visuals[0]
	hp = data.hp
	add_to_group("enemies")
	
	step_phase_offset = randf() * data.step_interval
	step_timer = step_phase_offset
	step_side = 1 if randf() > 0.5 else -1
	
	if data.sprite_frames:
		$AnimatedSprite2D.sprite_frames = data.sprite_frames
		$AnimatedSprite2D.play("default")
	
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
	
	if position.x <0: 
		position.x = 0
	if position.x > 832:
		position.x = 832
	
	if position.y >= LevelManager.current_level.danger_line:
		is_dead = true
		remove_from_group("enemies")
		SignalBus.enemy_reached_bottom.emit()
		LevelManager.lose_life()
		queue_free()

func take_damage(amount: int, hero_name: String):
	if is_dead:
		return false
	hp -= amount
	if hp <= 0:
		is_dead = true
		remove_from_group("enemies")
		LevelManager.register_kill(hero_name)
		if data.splits_into and data.split_count > 0:
			for split in data.split_count:
				var x_pos: float = self.global_position.x
				x_pos += 20.0 if split % 2 == 0 else - 20.0
				var y_pos: float = self.global_position.y
				var enemy = LevelManager.enemy_scene.instantiate()
				enemy.position = Vector2 (x_pos, y_pos)
				enemy.data = data.splits_into
				get_parent().add_child(enemy)
		queue_free()
		return true
	else:
		var visual_index = data.max_hp - hp
		if visual_index < data.hp_visuals.size():
			$ColorRect.color = data.hp_visuals[visual_index]
		return false
