extends TextureButton

var _shader_material: ShaderMaterial
@export var target_scene: String

func _ready():
	if material is ShaderMaterial:
		_shader_material = material
	
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_button_pressed)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	if _shader_material:
		_shader_material.set_shader_parameter("width", 0.0)

func _on_mouse_entered():
	if _shader_material:
		_shader_material.set_shader_parameter("width", 0.5)

func _on_mouse_exited():
	if _shader_material:
		_shader_material.set_shader_parameter("width", 0.0)
		
func _on_quit_pressed() -> void:
	get_tree().quit()
	

func _on_button_pressed():
	if target_scene:
		Globals.load_request = target_scene
		get_tree().change_scene_to_file("res://Scenes/Loading Screen.tscn")
	else:
		push_warning("No target scene assigned to button!")
