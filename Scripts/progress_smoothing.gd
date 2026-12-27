extends ProgressBar

func smooth_to(new_value: float, duration: float = 1.0) -> void:
	var tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(
		self, # Object to animate
		"value", # Property to animate
		new_value, # Final value
		duration # Duration in seconds
	)
