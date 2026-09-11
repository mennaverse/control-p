extends Control


const TWEEN_DURATION: float = 0.3
const POSITION_OFFSET: Vector2 = Vector2(0.0, 1.0)


@export var inner_panel: Control
@export var back_button: Button
@export var render_scaling_slider: HSlider
@export var render_scaling_label: Label


func _ready() -> void:
	hide.call_deferred()
	inner_panel.offset_transform_enabled = true
	back_button.pressed.connect(disappear)

	render_scaling_slider.value_changed.connect(_on_render_scaling_changed)
	render_scaling_slider.value = SettingsManager.settings.render_scaling
	render_scaling_label.text = str(SettingsManager.settings.render_scaling)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			disappear()


func appear() -> void:
	move_to_front()
	visible = true

	var tween: Tween = get_tree().create_tween().set_parallel(true)

	tween.tween_property(
			self,
			"modulate",
			Color.WHITE,
			TWEEN_DURATION
		) \
		.from(Color.TRANSPARENT) \
		.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
			inner_panel,
			"offset_transform_position_ratio",
			Vector2.ZERO,
			TWEEN_DURATION
		) \
		.from(POSITION_OFFSET) \
		.set_ease(Tween.EASE_IN_OUT) \
		.set_trans(Tween.TRANS_CIRC)


func disappear() -> void:
	var tween: Tween = get_tree().create_tween().set_parallel(true)

	tween.tween_property(
			self,
			"modulate",
			Color.TRANSPARENT,
			TWEEN_DURATION
		) \
		.from(Color.WHITE) \
		.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
			inner_panel,
			"offset_transform_position_ratio",
			POSITION_OFFSET,
			TWEEN_DURATION
		) \
		.from(Vector2.ZERO) \
		.set_ease(Tween.EASE_IN_OUT) \
		.set_trans(Tween.TRANS_CIRC)

	tween.finished.connect(_on_disappeared)


func _on_disappeared() -> void:
	visible = false


func _on_render_scaling_changed(value: float) -> void:
	SettingsManager.settings.render_scaling = value
	SettingsManager.save_settings()
	render_scaling_label.text = str(value)
