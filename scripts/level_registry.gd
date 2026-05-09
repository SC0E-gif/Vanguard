extends Resource
class_name LevelRegistry

@export var level_registry : Array[LevelData] = []

func get_level_data(level_id: PlayerManager.LEVELS) -> LevelData:
	for level_data in level_registry:
		if level_data.level_id == level_id:
			return level_data
	return null
