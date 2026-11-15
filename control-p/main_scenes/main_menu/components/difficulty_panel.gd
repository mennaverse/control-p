class_name DifficultyPanel
extends PanelContainer


signal selected(difficulty_name: StringName)


@export var difficulty_name: StringName
@export var texture_rect: TextureRect
@export var name_label: RichTextLabel
@export var description_label: RichTextLabel
@export var select_button: Button

var difficulty: Dictionary


func _ready() -> void:
	difficulty = DifficultyManager.get_difficulty_info(difficulty_name)
	name_label.text = difficulty.get("name", "")
	description_label.text = difficulty.get("description", "")
	texture_rect.texture = load(difficulty.get("texture", null))
	select_button.pressed.connect(_on_select_button_pressed)


func _on_select_button_pressed() -> void:
	selected.emit(difficulty_name)
