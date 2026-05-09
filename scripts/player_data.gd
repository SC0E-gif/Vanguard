extends Resource
class_name PlayerData

@export var essence: int = 0
@export var collection: Dictionary = {
	PlayerManager.HEROES.TESS : {"unlocked": true, "duplicates": 0},
	PlayerManager.HEROES.ORIN : {"unlocked": true, "duplicates": 0},
	PlayerManager.HEROES.ANNA : {"unlocked": false, "duplicates": 0}
}
@export var pulls_since_rare: int = 0
@export var pulls_since_legendary: int = 0

@export var level_progress: Dictionary = {
	PlayerManager.LEVELS.LEVEL_1: {
		"beaten": false,
		"highest_lives": 0,
		"best_essence": 0,
		"stars": 0
	}
}
