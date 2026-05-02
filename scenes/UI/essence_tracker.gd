extends Label

func _ready() -> void:
	self.text = "Essence: " + str(PlayerManager.player_data.essence)
