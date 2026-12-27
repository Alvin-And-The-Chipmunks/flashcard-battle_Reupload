extends TextureButton

@export var weaponLevel: int
var _shader_material: ShaderMaterial

func _get_all_weapon_buttons() -> Array:
	var parent_group = get_parent()
	var root = parent_group.get_parent()
	
	var all_buttons = []
	for group in root.get_children():
		if not group is Control:
			continue
		for button in group.get_children():
			if button is TextureButton:
				all_buttons.append(button)
	
	return all_buttons

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pressed.connect(_on_button_pressed)

	var playerLvl = Globals.get_player_value("level")
	var playerSelected = Globals.get_player_value("weaponLvl")
	
	if (self.weaponLevel > playerLvl):
		self.disabled = true
		self.modulate.a = 0.20
	
	if (self.weaponLevel == playerSelected):
		_update_shader_width(0.4)
	else:
		_update_shader_width(0.0)

func _update_shader_width(width: float) -> void:
	if material is ShaderMaterial:
		_shader_material = material
		_shader_material.set_shader_parameter("width", width)

func _on_button_pressed():
	var all_buttons = _get_all_weapon_buttons()
	for button in all_buttons:
		if button.weaponLevel == weaponLevel:
			button._update_shader_width(0.4)
		else:
			button._update_shader_width(0.0)

	Globals.set_player_value("weaponLvl", self.weaponLevel)
