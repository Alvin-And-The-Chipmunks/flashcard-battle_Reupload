extends Sprite2D

func _ready() -> void:
	var playerLvl = Globals.get_player_value("level")
	
	if (4 > playerLvl):
		$"../../Gameplay Settings/Inventory/Leggings/Leggings Selection/Legs2".disabled = true
		$"../../Gameplay Settings/Inventory/Leggings/Leggings Selection/Legs2".modulate.a = 0.20
		
	if (1 > playerLvl):
		$"../../Gameplay Settings/Inventory/Leggings/Leggings Selection/Legs1".disabled = true
		$"../../Gameplay Settings/Inventory/Leggings/Leggings Selection/Legs1".modulate.a = 0.20

func _on_no_selection_pressed() -> void:
	self.texture = null
	Globals.set_player_value("chestplateLvl", 0)


func _on_chest_1_pressed() -> void:
	self.texture = load("res://Sprites/chest1.png")
	Globals.set_player_value("chestplateLvl", 1)


func _on_chest_2_pressed() -> void:
	self.texture = load("res://Sprites/chest2.png")
	Globals.set_player_value("chestplateLvl", 4)
