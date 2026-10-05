@tool
class_name AmmoContainer
extends Control


const APPEAR_TWEEN_DURATION: float = 0.5
const APPEAR_TWEEN_POSITION_RATIO_X: float = 0.3
const SELECTED_HEIGHT: float = 0.85
const DESELECTED_HEIGHT: float = -0.1

@export var texture: Texture2D
@export var color: Color = Color.GRAY
@export var bullet_type: BulletType

@export var ammo_label: Label
@export var max_ammo_label: Label
@export var texture_rect: TextureRect
@export var panel_fill: ColorRect
@export var panel: ColorRect
@export var blackout_panel: ColorRect

var player_has_bullet_upgrade: bool = false


func _ready() -> void:
	if texture:
		texture_rect.texture = texture
	if color:
		panel_fill.set_instance_shader_parameter("printer_color", color)
	if bullet_type and ammo_label:
		ammo_label.text = str(bullet_type.default_ammo_amount)
	if bullet_type and max_ammo_label:
		max_ammo_label.text = str(bullet_type.max_ammo_amount)
	panel.show()


func set_ammo(amount: int) -> void:
	ammo_label.text = str(amount)


func set_blackout_visible(_is_visible: bool) -> void:
	player_has_bullet_upgrade = not _is_visible
	var tween: Tween = create_tween()
	if _is_visible:
		tween.tween_property(blackout_panel, "offset_transform_position_ratio:x", 0.0, APPEAR_TWEEN_DURATION) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT) \
			.from(1.0)
	else:
		tween.tween_property(blackout_panel, "offset_transform_position_ratio:x", 1.0, APPEAR_TWEEN_DURATION) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT) \
			.from(0.0)


func set_selected(is_active: bool) -> void:
	var target_height: float = SELECTED_HEIGHT if is_active else DESELECTED_HEIGHT

	if is_active:
		set_visual_selected()
	else:
		set_visual_unselected()
	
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


func set_visual_selected() -> void:
	var tween: Tween = create_tween()

	tween.tween_property(panel, "modulate", Color.TRANSPARENT, APPEAR_TWEEN_DURATION) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT) \
		.from(Color.WHITE)


func set_visual_unselected() -> void:
	var tween: Tween = create_tween()

	tween.tween_property(panel, "modulate", Color.WHITE, APPEAR_TWEEN_DURATION) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT) \
		.from(Color.TRANSPARENT)
