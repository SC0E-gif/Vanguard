class_name LevelData
extends Resource

@export var name: String = "Level Name"
@export var level_id: PlayerManager.LEVELS
@export var color: Color = Color.RED
@export var danger_line: float = 1120.0
@export var battlefield_width: float = 832.0
@export var danger_line_color: Color = Color(1, 0, 0, .8)
@export var waves: Array[WaveData] = []
@export var lives: int = 10
@export var one_star_threshold: int = 500
@export var two_star_threshold: int = 1000  
@export var three_star_threshold: int = 1500
@export var background: Resource = null

func get_stars(essence_earned): 
	if essence_earned >= three_star_threshold:
		return 3
	elif essence_earned >= two_star_threshold:
		return 2
	elif essence_earned >= one_star_threshold:
		return 1
	else:
		return 0
