extends Panel

func _ready():
	$"Player/Username input".text = Globals.get_player_value("name")
	match Globals.get_player_value("gender"):
		"Male": $"Player/Gender Selection".selected = 0
		"Female": $"Player/Gender Selection".selected = 1
	$"../Label/Label".text = str(Globals.get_player_value("level"))
	
func _on_line_edit_text_changed(new_text: String) -> void:
	Globals.set_player_value("name", new_text)

func _on_option_button_item_selected(index: int) -> void:
	var Gender: String
	match index:
		0: Gender = "Male"
		1: Gender = "Female"
		_: Gender = "Male"
	Globals.set_player_value("gender", Gender)


func _on_weapons_gui_input(event: InputEvent) -> void:
	if(event is InputEventMouseButton):
		$"../Weapons".visible = false
	else:
		return


func _on_texture_button_pressed() -> void:
	$"../Weapons".visible = true
