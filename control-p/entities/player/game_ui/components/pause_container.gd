class_name PauseContainer
extends Control


func appear() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_post_appear.call_deferred()


func disappear() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _post_appear() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale:y", 1.0, 0.3).from(0.0)
