extends Sprite2D

func _ready() -> void:
	$Chestplate.texture = load(Globals.get_armor(Globals.get_player_value("chestplateLvl"), "chest").texture)
	$Leggings.texture = load(Globals.get_armor(Globals.get_player_value("leggingLvl"), "legs").texture)
