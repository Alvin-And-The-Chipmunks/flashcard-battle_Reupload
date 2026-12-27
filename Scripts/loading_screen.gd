extends Control

# Scene to load
var target_scene: String = Globals.load_request
@export var min_load_time: float = 0.5

var progress = []
var scene_load_status = 0

func _ready():
	if target_scene.is_empty():
		push_error("No target scene specified")
		return
	
	ResourceLoader.load_threaded_request(target_scene)

func _process(_delta):
	if target_scene.is_empty():
		return
	
	# Check the load status
	scene_load_status = ResourceLoader.load_threaded_get_status(target_scene, progress)
	
	match scene_load_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			# Update progress bar
			var _percent = int(progress[0] * 100)
		
		ResourceLoader.THREAD_LOAD_LOADED:
			await get_tree().create_timer(min_load_time).timeout
			
			var new_scene = ResourceLoader.load_threaded_get(target_scene)
			
			get_tree().change_scene_to_packed(new_scene)
		
		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Loading failed: " + target_scene)
