extends Node


const DURATION: float = 1.0

@export var fader: Control


func _ready() -> void:
	fader.modulate = Color.TRANSPARENT


func fade_in() -> void:
	await _fade(Color.BLACK)


func fade_out() -> void:
	await _fade(Color.TRANSPARENT)


func _fade(color: Color) -> void:
	var tween: PropertyTweener = get_tree().create_tween().tween_property(
		fader,
		"modulate",
		color,
		DURATION,
	)
	
	await tween.finished
