extends Node


const TWEEN_DURATION: float = 0.3
const POSITION_OFFSET: Vector2 = Vector2(0.0, 1.0)


@export var main_panel: Control
@export var inner_panel: Control
@export var back_button: Button

@export var render_scaling_slider: HSlider
@export var render_scaling_label: Label

@export var fullscreen_toggle: Button
@export var fullscreen_label: Label

@export var master_volume_slider: HSlider
@export var master_volume_label: Label

@export var music_volume_slider: HSlider
@export var music_volume_label: Label

@export var sound_volume_slider: HSlider
@export var sound_volume_label: Label

@export var mouse_sensitivity_slider: HSlider
@export var mouse_sensitivity_label: Label

@export var lang_label: Label
@export var lang_en_button: Button
@export var lang_br_button: Button


func _ready() -> void:
	SettingsManager.apply_settings()

	main_panel.hide.call_deferred()
	inner_panel.offset_transform_enabled = true
	back_button.pressed.connect(disappear)

	render_scaling_slider.value_changed.connect(_on_render_scaling_changed)
	render_scaling_slider.value = SettingsManager.settings.render_scaling
	render_scaling_label.text = str(SettingsManager.settings.render_scaling)

	fullscreen_toggle.pressed.connect(_on_fullscreen_toggled)
	fullscreen_toggle.button_pressed = SettingsManager.settings.fullscreen
	if fullscreen_toggle.button_pressed:
		fullscreen_label.text = tr("On")
	else:
		fullscreen_label.text = tr("Off")

	master_volume_slider.value_changed.connect(_on_master_volume_changed)
	master_volume_slider.value = SettingsManager.settings.master_volume
	master_volume_label.text = str(SettingsManager.settings.master_volume)

	music_volume_slider.value_changed.connect(_on_music_volume_changed)
	music_volume_slider.value = SettingsManager.settings.music_volume
	music_volume_label.text = str(SettingsManager.settings.music_volume)

	sound_volume_slider.value_changed.connect(_on_sound_volume_changed)
	sound_volume_slider.value = SettingsManager.settings.sound_volume
	sound_volume_label.text = str(SettingsManager.settings.sound_volume)

	mouse_sensitivity_slider.value_changed.connect(_on_mouse_sensitivity_changed)
	mouse_sensitivity_slider.value = SettingsManager.settings.mouse_sensitivity
	mouse_sensitivity_label.text = str(SettingsManager.settings.mouse_sensitivity)

	lang_label.text = SettingsManager.settings.language.to_upper()
	lang_en_button.pressed.connect(_on_lang_pressed.bind("en-US"))
	lang_br_button.pressed.connect(_on_lang_pressed.bind("pt-BR"))


func appear() -> void:
	main_panel.visible = true

	var tween: Tween = create_tween().set_parallel(true)

	tween.tween_property(
			main_panel,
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
	var tween: Tween = create_tween().set_parallel(true)

	tween.tween_property(
			main_panel,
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

	tween.tween_callback(_on_disappeared).set_delay(TWEEN_DURATION)


func _on_disappeared() -> void:
	main_panel.visible = false


func _on_render_scaling_changed(value: float) -> void:
	SettingsManager.settings.render_scaling = value
	SettingsManager.save_settings()
	render_scaling_label.text = str(value)


func _on_fullscreen_toggled() -> void:
	SettingsManager.settings.fullscreen = fullscreen_toggle.button_pressed
	SettingsManager.save_settings()
	if fullscreen_toggle.button_pressed:
		fullscreen_label.text = tr("On")
	else:
		fullscreen_label.text = tr("Off")


func _on_master_volume_changed(value: float) -> void:
	SettingsManager.settings.master_volume = value
	SettingsManager.save_settings()
	master_volume_label.text = str(value)


func _on_music_volume_changed(value: float) -> void:
	SettingsManager.settings.music_volume = value
	SettingsManager.save_settings()
	music_volume_label.text = str(value)


func _on_sound_volume_changed(value: float) -> void:
	SettingsManager.settings.sound_volume = value
	SettingsManager.save_settings()
	sound_volume_label.text = str(value)


func _on_mouse_sensitivity_changed(value: float) -> void:
	SettingsManager.settings.mouse_sensitivity = value
	SettingsManager.save_settings()
	mouse_sensitivity_label.text = str(value)


func _on_lang_pressed(lang: String) -> void:
	SettingsManager.settings.language = lang
	SettingsManager.save_settings()
	lang_label.text = lang.to_upper()
