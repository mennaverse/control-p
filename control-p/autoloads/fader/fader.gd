extends Control


const DURATION: float = 1.0


func _ready() -> void:
	modulate = Color.TRANSPARENT


func fade_in() -> void:
	await _fade(Color.BLACK)


func fade_out() -> void:
	await _fade(Color.TRANSPARENT)


func _fade(color: Color) -> void:
	print("fading to: ", color)
	var tween: PropertyTweener = get_tree().create_tween().tween_property(
		self,
		"modulate",
		color,
		DURATION,
	)
	
	await tween.finished
