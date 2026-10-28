class_name MainMenu
extends Control


@export var main_control: MainControl
@export var difficulty_control: DifficultyControl
@export var game_scene: String


func _ready() -> void:
	main_control.play_pressed.connect(_on_play_pressed)
	difficulty_control.back_pressed.connect(_on_difficulty_back_pressed)
	difficulty_control.difficulty_selected.connect(_on_difficulty_selected)


func _on_play_pressed() -> void:
	difficulty_control.appear()


func _on_difficulty_back_pressed() -> void:
	main_control.appear()


func _on_difficulty_selected(difficulty: StringName) -> void:
	DifficultyManager.set_difficulty(difficulty)
	LevelManager.change_level(game_scene)
