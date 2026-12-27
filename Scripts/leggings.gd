extends Sprite2D

func _ready() -> void:
	var playerLvl = Globals.get_player_value("level")
	
	if (4 > playerLvl):
		$"../../Gameplay Settings/Inventory/Chestplate/Chestplate Selection/Chest2".disabled = true
		$"../../Gameplay Settings/Inventory/Chestplate/Chestplate Selection/Chest2".modulate.a = 0.20
		
	if (1 > playerLvl):
		$"../../Gameplay Settings/Inventory/Chestplate/Chestplate Selection/Chest1".disabled = true
		$"../../Gameplay Settings/Inventory/Chestplate/Chestplate Selection/Chest1".modulate.a = 0.20

func _on_no_selection_pressed() -> void:
	self.texture = null
	Globals.set_player_value("leggingLvl", 0)


func _on_legs_1_pressed() -> void:
	self.texture = load("res://Sprites/legs1.png")
	Globals.set_player_value("leggingLvl", 1)


func _on_legs_2_pressed() -> void:
	self.texture = load("res://Sprites/legs2.png")
	Globals.set_player_value("leggingLvl", 4)
