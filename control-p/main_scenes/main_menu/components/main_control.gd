class_name MainControl
extends Control


signal play_pressed()


const TWEEN_DURATION: float = 0.5


@export_file("*.tscn") var credits_scene: String
@export var tutorial_scene: String
@export var play_tutorial_button: Button
@export var play_button: Button
@export var settings_button: Button
@export var credits_button: Button
@export var exit_button: Button


func _ready() -> void:
	play_tutorial_button.pressed.connect(_on_play_tutorial_button_pressed)
	play_tutorial_button.mouse_entered.connect(_on_button_mouse_entered.bind(play_tutorial_button))
	play_tutorial_button.mouse_exited.connect(_on_button_mouse_exited.bind(play_tutorial_button))

	play_button.pressed.connect(_on_play_button_pressed)
	play_button.mouse_entered.connect(_on_button_mouse_entered.bind(play_button))
	play_button.mouse_exited.connect(_on_button_mouse_exited.bind(play_button))

	settings_button.pressed.connect(_on_settings_button_pressed)
	settings_button.mouse_entered.connect(_on_button_mouse_entered.bind(settings_button))
	settings_button.mouse_exited.connect(_on_button_mouse_exited.bind(settings_button))

	credits_button.pressed.connect(_on_credits_button_pressed)
	credits_button.mouse_entered.connect(_on_button_mouse_entered.bind(credits_button))
	credits_button.mouse_exited.connect(_on_button_mouse_exited.bind(credits_button))

	exit_button.pressed.connect(_on_exit_button_pressed)
	exit_button.mouse_entered.connect(_on_button_mouse_entered.bind(exit_button))
	exit_button.mouse_exited.connect(_on_button_mouse_exited.bind(exit_button))


func appear() -> void:
	show()
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_position_ratio:x", 0.0, TWEEN_DURATION) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)


func disappear() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_position_ratio:x", -1.0, TWEEN_DURATION) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)
	tween.tween_callback(hide)


func _on_play_tutorial_button_pressed() -> void:
	PlayerManager.reset_run()
	DifficultyManager.set_difficulty(&"normal")
	LevelManager.change_level(tutorial_scene)


func _on_play_button_pressed() -> void:
	play_pressed.emit()
	disappear()


func _on_settings_button_pressed() -> void:
	SettingsPanel.appear.call_deferred()

func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file(credits_scene)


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
