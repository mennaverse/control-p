class_name CheckpointReachedContainer
extends Control


const TWEEN_DURATION: float = 2.0


func _ready() -> void:
	hide()


func appear() -> void:
	modulate.a = 1.0
	visible = true

	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, TWEEN_DURATION)
	tween.tween_callback(hide).set_delay(TWEEN_DURATION)
