extends Node
#autoload PlayerManager

@export var player_data: PlayerData

@onready var hero_registry: HeroRegistry 
@onready var level_registry: LevelRegistry

var last_pull_result: HeroData = null
var last_10_pull_results: Array[HeroData] = []
var selected_heroes: Array[HeroData] = []
var selected_level: LevelData
var roster_selected_hero: HeroData = null
var from_ten_pull: bool = false
var from_one_pull: bool = false
var pull_animation_played: bool = false

enum HEROES {ZANDER, LIRAEL, ANNA, SYLVARA, DRACO, SILVER, GARREN, ORIN, TESS,
	ALDRIC, BRAK, VORN, PETRA, DUSK, CALLA, KAEL, MAREN, BRYNN, TALON, MORDAIN,
	SABLE, THERON, VESPER, VEX, ROOK, ALDUIN, SERA, VALDRIS, DEVON, WREN,
	DORIAN, IDRIS, RAVENNA, LUNA, RISS}
enum RARITIES {COMMON, RARE, LEGENDARY}
enum LEVELS {LEVEL_1, LEVEL_2, LEVEL_3, LEVEL_4, LEVEL_5, LEVEL_6, LEVEL_7, LEVEL_8, LEVEL_9, LEVEL_10}

func _ready():
	if FileAccess.file_exists("user://player_data.tres"):
		load_player_data()
		migrate_collection()
	else:
		initialize_new_player_data()
	hero_registry = ResourceLoader.load("res://resources/hero_registry.tres")
	level_registry = ResourceLoader.load("res://resources/level_registry.tres")

func initialize_new_player_data():
	player_data = PlayerData.new()
	for hero in HEROES.values():
		player_data.collection[hero] = {"unlocked": false, "duplicates": 0}
	PlayerManager.player_data.collection[PlayerManager.HEROES.ANNA]["unlocked"] = true
	PlayerManager.player_data.collection[PlayerManager.HEROES.ORIN]["unlocked"] = true
	PlayerManager.player_data.collection[PlayerManager.HEROES.ALDRIC]["unlocked"] = true
	for level in LEVELS.values():
		player_data.level_progress[level] = {
			"beaten": false,
			"highest_lives": 0,
			"best_essence": 0,
			"stars": 0
		}

func load_player_data():
	player_data = ResourceLoader.load("user://player_data.tres")

func save_player_data():
	ResourceSaver.save(player_data, "user://player_data.tres")

func pull():
	if player_data.essence < 100:
		return
	pull_animation_played = false
	player_data.essence -= 100
	var roll = randf()
	var pull_rarity: PlayerManager.RARITIES
	if player_data.pulls_since_legendary == 49 or roll > .97:
		pull_rarity = PlayerManager.RARITIES.LEGENDARY
		player_data.pulls_since_rare = 0
		player_data.pulls_since_legendary = 0
	elif player_data.pulls_since_rare == 9 or roll > .90:
		pull_rarity = PlayerManager.RARITIES.RARE
		player_data.pulls_since_rare = 0
		player_data.pulls_since_legendary += 1
	else:
		pull_rarity = PlayerManager.RARITIES.COMMON
		player_data.pulls_since_rare += 1
		player_data.pulls_since_legendary += 1
	var pool = hero_registry.get_rarity_pool(pull_rarity)
	var pulled_hero = pool.pick_random()
	last_pull_result = pulled_hero
	if player_data.collection[pulled_hero.hero_id]["unlocked"]:
		player_data.collection[pulled_hero.hero_id]["duplicates"] += 1
	else: 
		player_data.collection[pulled_hero.hero_id]["unlocked"] = true
	save_player_data()
	return pulled_hero
	
func pull_ten():
	if player_data.essence < 950:
		return
	player_data.essence += 50
	last_10_pull_results = [
		pull(),
		pull(),
		pull(),
		pull(),
		pull(),
		pull(),
		pull(),
		pull(),
		pull(),
		pull()
	]

func migrate_collection():
	for hero in PlayerManager.HEROES.values():
		if not player_data.collection.has(hero):
			player_data.collection[hero] = {"unlocked": false, "duplicates": 0}
	for level in LEVELS.values():
		if not player_data.level_progress.has(level):
			player_data.level_progress[level] = {
				"beaten": false,
				"highest_lives": 0,
				"best_essence": 0,
				"stars": 0
			}

func get_sorted_heroes() -> Array[HeroData]:
	var heroes = hero_registry.hero_registry.duplicate()
	heroes.sort_custom(func(a,b):
		if a.rarity != b.rarity:
			return a.rarity > b.rarity
		return a.name < b.name)
	return heroes
