class_name MainMenu
extends Control


@export var game_scene: String
@export var play_button: Button
@export var settings_button: Button
@export var exit_button: Button


func _ready() -> void:
	play_button.pressed.connect(_on_play_button_pressed)
	play_button.mouse_entered.connect(_on_button_mouse_entered.bind(play_button))
	play_button.mouse_exited.connect(_on_button_mouse_exited.bind(play_button))

	settings_button.pressed.connect(_on_settings_button_pressed)
	settings_button.mouse_entered.connect(_on_button_mouse_entered.bind(settings_button))
	settings_button.mouse_exited.connect(_on_button_mouse_exited.bind(settings_button))

	exit_button.pressed.connect(_on_exit_button_pressed)
	exit_button.mouse_entered.connect(_on_button_mouse_entered.bind(exit_button))
	exit_button.mouse_exited.connect(_on_button_mouse_exited.bind(exit_button))



func _on_play_button_pressed() -> void:
	LevelManager.change_level(game_scene)


func _on_settings_button_pressed() -> void:
	SettingsPanel.appear.call_deferred()


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_button_mouse_entered(button: Button) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(
			button,
			"offset_transform_position_ratio:x",
			0.1,
			0.2,
		) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)


func _on_button_mouse_exited(button: Button) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(
			button,
			"offset_transform_position_ratio:x",
			0.0,
			0.2,
		) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)
