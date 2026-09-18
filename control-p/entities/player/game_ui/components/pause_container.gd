class_name PauseContainer
extends Control


@export var resume_button: Button
@export var collectables_button: Button
@export var settings_button: Button
@export var quit_menu_button: Button
@export var quit_desktop_button: Button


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
