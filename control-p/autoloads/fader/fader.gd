extends Node


const DURATION: float = 1.0

@export var fader: Control
@export var progress_bar: TextureProgressBar


func _ready() -> void:
	fader.modulate = Color.TRANSPARENT
	LevelManager.progress_changed.connect(_on_progress_changed)


func fade_in() -> void:
	await _fade(Color.WHITE)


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


func _on_progress_changed(progress: float) -> void:
	progress_bar.value = progress * 100.0
