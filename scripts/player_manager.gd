extends Node
#autoload PlayerManager

@export var player_data: PlayerData

@onready var hero_registry: HeroRegistry 

var last_pull_result: HeroData = null
var last_10_pull_results: Array[HeroData] = []
var selected_heroes: Array[HeroData] = []

enum HEROES {MERRIWEATHER, VALE, ZANDER, LIRAEL, SHAR, HENRY, GREN, ANNA, ISAAC, ROWAN, SYLVARA, DRACO, SILVER, PHAN}
enum RARITIES {COMMON, RARE, LEGENDARY}

func _ready():
	if FileAccess.file_exists("user://player_data.tres"):
		load_player_data()
		migrate_collection()
	else:
		initialize_new_player_data()
	hero_registry = ResourceLoader.load("res://resources/hero_registry.tres")


func initialize_new_player_data():
	player_data = PlayerData.new()
	for hero in HEROES.values():
		player_data.collection[hero] = {"unlocked": false, "duplicates": 0}

func load_player_data():
	player_data = ResourceLoader.load("user://player_data.tres")

func save_player_data():
	ResourceSaver.save(player_data, "user://player_data.tres")

func pull():
	if player_data.essence < 100:
		return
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
	if player_data.essence < 1000:
		return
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
	save_player_data()

func migrate_collection():
	for hero in PlayerManager.HEROES.values():
		if not player_data.collection.has(hero):
			player_data.collection[hero] = {"unlocked": false, "duplicates": 0}
