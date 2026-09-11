extends Control


@export var inner_panel: Control


func _ready() -> void:
	hide.call_deferred()
	set_deferred("mouse_filter", Control.MOUSE_FILTER_IGNORE)


func appear() -> void:
	visible = true
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.3).from(0.0)
	tween.tween_property(inner_panel, "position:y", 0.0, 0.3).from(size.y)
	mouse_filter = Control.MOUSE_FILTER_STOP


func disappear() -> void:
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 0.3).from(1.0)
	tween.tween_property(inner_panel, "position:y", size.y, 0.3).from(0.0)
	tween.finished.connect(_on_disappeared)


func _on_disappeared() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
