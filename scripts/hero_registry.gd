# To add a new hero:
# 1. Add hero ID to HEROES enum in player_manager.gd
# 2. Restart Godot
# 3. Create new HeroData resource
# 4. Populate HeroData (name, rarity, hero_id, color, collision_rects, portrait)
# 5. Add to hero_registry.tres

extends Resource
class_name HeroRegistry

@export var hero_registry: Array[HeroData] = []

func get_rarity_pool(rarity: PlayerManager.RARITIES) -> Array[HeroData]:
	var rarity_pool: Array[HeroData] = []
	for hero in hero_registry:
		if hero.rarity == rarity:
			rarity_pool.append(hero)
	return rarity_pool

func get_hero_data(hero_id: PlayerManager.HEROES) -> HeroData:
	for hero in hero_registry:
		if hero.hero_id == hero_id:
			return hero 
	return null
