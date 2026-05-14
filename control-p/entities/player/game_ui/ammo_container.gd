@tool
class_name AmmoContainer
extends Control


@export var texture: Texture2D

@onready var texture_rect: TextureRect = %TextureRect
@onready var panel_fill: Panel = %PanelFill
@onready var panel: Panel = %Panel


func _ready() -> void:
	if texture:
		texture_rect.texture = texture


func set_selected(is_active: bool) -> void:
	var target_height: float = 0.85 if is_active else -0.1

	if is_active:
		fade_out_panel()
	else:
		fade_in_panel()
	
	var tween: Tween = create_tween()
	
	tween.tween_method(
		_update_shader_height, 
		get_current_height(),
		target_height,
		0.3
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _update_shader_height(value: float) -> void:
	panel_fill.set_instance_shader_parameter(&"height_filled", value)


func get_current_height() -> float:
	if not panel_fill.get_instance_shader_parameter(&"height_filled"):
		return 0.0

	return panel_fill.get_instance_shader_parameter(&"height_filled")


func fade_out_panel() -> void:
	var tween: Tween = create_tween()
	
	tween.tween_property(panel, "modulate", Color.TRANSPARENT, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)


func fade_in_panel() -> void:
	var tween: Tween = create_tween()
	
	# Transiciona de volta para a cor normal (completamente opaco)
	tween.tween_property(panel, "modulate", Color.WHITE, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
