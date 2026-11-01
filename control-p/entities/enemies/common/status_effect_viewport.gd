class_name StatusEffectViewport
extends Node3D


@export var status_effect_component: StatusEffectComponent
@export var effects: Dictionary[StringName, TextureRect] = {}
@export var indicator_parent: Control
@export var indicator_scene: PackedScene

var _indicators: Dictionary[StringName, StatusEffectIndicator] = {}


func _ready() -> void:
	status_effect_component.effect_applied.connect(_on_effect_applied)
	status_effect_component.effect_stacked.connect(_on_effect_stacked)
	status_effect_component.effect_removed.connect(_on_effect_removed)
	status_effect_component.effect_progress.connect(_on_effect_progress)

	for effect: StatusEffect in status_effect_component.active:
		_on_effect_applied(effect.type.name)
		_sync_progress(effect.type.name)


func _on_effect_applied(effect_name: StringName) -> void:
	if _indicators.has(effect_name):
		return

	var effect: StatusEffect = _find_effect(effect_name)
	if not effect or not indicator_scene or not indicator_parent:
		return

	var indicator: StatusEffectIndicator = indicator_scene.instantiate()
	indicator_parent.add_child(indicator)
	indicator.set_icon(effect.type.icon)
	_indicators[effect_name] = indicator


func _on_effect_stacked(effect_name: StringName) -> void:
	_sync_progress(effect_name)


func _on_effect_removed(effect_name: StringName) -> void:
	var indicator: StatusEffectIndicator = _indicators.get(effect_name)
	if indicator:
		_indicators.erase(effect_name)
		indicator.queue_free()


func _on_effect_progress(effect_name: StringName, elapsed_ratio: float) -> void:
	var indicator: StatusEffectIndicator = _indicators.get(effect_name)
	if indicator:
		indicator.set_remaining_ratio(elapsed_ratio)


func _sync_progress(effect_name: StringName) -> void:
	var effect: StatusEffect = _find_effect(effect_name)
	if not effect or effect.duration <= 0.0:
		return

	var instance: StatusEffectInstance = status_effect_component.active[effect]
	var elapsed_ratio := instance.elapsed / effect.duration
	_on_effect_progress(effect_name, elapsed_ratio)


func _find_effect(effect_name: StringName) -> StatusEffect:
	for effect: StatusEffect in status_effect_component.active:
		if effect.type.name == effect_name:
			return effect

	return null
