extends Label

func _ready():
	self.text = Globals.get_player_value("name")

func _on_line_edit_text_changed(new_text: String) -> void:
	self.text = new_text
