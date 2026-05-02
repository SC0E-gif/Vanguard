extends Resource
class_name PlayerData

@export var essence: int = 0
@export var collection: Dictionary = {
	PlayerManager.HEROES.MERRIWEATHER : {"unlocked": false, "duplicates": 0},
	PlayerManager.HEROES.ZANDER : {"unlocked": false, "duplicates": 0},
	PlayerManager.HEROES.VALE : {"unlocked": false, "duplicates": 0}
}
@export var pulls_since_rare: int = 0
@export var pulls_since_legendary: int = 0
