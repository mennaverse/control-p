class_name MainMenu
extends Control


@export var game_scene: String
@export var play_button: Button
@export var settings_button: Button
@export var exit_button: Button


func _ready() -> void:
	play_button.pressed.connect(_on_play_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)


func _on_play_button_pressed() -> void:
	LevelManager.change_level(game_scene)


func _on_settings_button_pressed() -> void:
	SettingsPanel.appear.call_deferred()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
