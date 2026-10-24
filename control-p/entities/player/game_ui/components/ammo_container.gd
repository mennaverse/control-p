@tool
class_name AmmoContainer
extends Control


const AMOUNT_ACQUIRED_TWEEN_DURATION: float = 0.5
const APPEAR_TWEEN_DURATION: float = 0.5
const APPEAR_TWEEN_POSITION_RATIO_X: float = 0.3
const SELECTED_HEIGHT: float = 0.85
const DESELECTED_HEIGHT: float = -0.1

@export var texture: Texture2D
@export var color: Color = Color.GRAY
@export var bullet_type: BulletType

@export var amount_acquired_label: Label
@export var ammo_label: Label
@export var max_ammo_label: Label
@export var texture_rect: TextureRect
@export var panel_fill: ColorRect
@export var panel: ColorRect
@export var blackout_panel: ColorRect

var player_has_bullet_upgrade: bool = false
var animating: bool = false
var current_acquire_ammo_tween: Tween


func _ready() -> void:
	if texture:
		texture_rect.texture = texture
	if color:
		panel_fill.set_instance_shader_parameter("printer_color", color)
	if bullet_type and ammo_label:
		ammo_label.text = str(bullet_type.default_ammo_amount)
	if bullet_type and max_ammo_label:
		max_ammo_label.text = str(bullet_type.max_ammo_amount)
	if amount_acquired_label:
		amount_acquired_label.text = "25+"
		amount_acquired_label.hide()
	panel.show()


func set_ammo(amount: int) -> void:
	ammo_label.text = str(amount)


func acquire_ammo(amount: int) -> void:
	if animating and current_acquire_ammo_tween:
		current_acquire_ammo_tween.kill()
		animating = false

	if animating:
		return

	if amount_acquired_label:
		amount_acquired_label.text = str(amount) + "+"
		amount_acquired_label.show()
		amount_acquired_label.offset_transform_position_ratio.x = 4.0
		amount_acquired_label.modulate.a = 1.0
		animating = true

		current_acquire_ammo_tween = create_tween()
		current_acquire_ammo_tween.tween_property(amount_acquired_label, "offset_transform_position_ratio:x", -1.5, AMOUNT_ACQUIRED_TWEEN_DURATION) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT) \
			.from(4.0)
		current_acquire_ammo_tween.tween_property(amount_acquired_label, "modulate:a", 0.0, AMOUNT_ACQUIRED_TWEEN_DURATION) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT) \
			.set_delay(AMOUNT_ACQUIRED_TWEEN_DURATION) \
			.from(1.0)
		current_acquire_ammo_tween.tween_callback(amount_acquired_label.hide).set_delay(AMOUNT_ACQUIRED_TWEEN_DURATION * 2.0)
		current_acquire_ammo_tween.tween_callback(func() -> void:
			animating = false
		).set_delay(AMOUNT_ACQUIRED_TWEEN_DURATION * 2.0)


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
