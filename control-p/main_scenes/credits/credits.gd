extends Control

@export_file("*.tscn") var main_menu_scene: String
@export var return_button: Button

func _ready() -> void:
	return_button.pressed.connect(_on_return_button_pressed)


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file(main_menu_scene)
