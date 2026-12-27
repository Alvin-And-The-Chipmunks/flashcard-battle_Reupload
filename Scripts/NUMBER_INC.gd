extends Label

var current_value: int = 0

func smooth_to_value(new_value: int, duration: float = 2.0, prefix: String = "", suffix: String = "") -> void:
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_method(
		_update_label_value, # Function to call
		current_value, # Starting value
		new_value, # Ending value
		duration # Duration
	).set_ease(Tween.EASE_IN_OUT)
	
	_update_label_value(current_value, prefix, suffix)

func _update_label_value(value: float, prefix: String = "", suffix: String = "") -> void:
	var rounded = snappedf(value, 0.01)
	text = prefix + str(rounded) + suffix
