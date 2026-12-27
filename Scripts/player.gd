extends Sprite2D

func _ready():
	var new_texture
	match Globals.get_player_value("gender"):
		"Male": new_texture = load("res://Sprites/character1.png")
		"Female": new_texture = load("res://Sprites/character2.png")
		

	
	$".".texture = new_texture
	
	$Chestplate.texture = load(Globals.get_armor(Globals.get_player_value("chestplateLvl"), "chest").texture)
	$Leggings.texture = load(Globals.get_armor(Globals.get_player_value("leggingLvl"), "legs").texture)


func _on_option_button_item_selected(index: int) -> void:
	var new_texture
	match index:
		0: new_texture = load("res://Sprites/character1.png")
		1: new_texture = load("res://Sprites/character2.png")
		_: new_texture = load("res://Sprites/character1.png")
		
	$".".texture = new_texture
