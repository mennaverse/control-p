class_name GameUI
extends Control


var shader_health: float = 1.0:
	set(value):
		shader_health = value
		health_bar_fill.material.set_shader_parameter("health", value)
var shader_damage: float = 1.0:
	set(value):
		shader_damage = value
		health_bar_ghost.material.set_shader_parameter("health", value)
var max_health: int

@onready var health_bar_fill: ColorRect = %HealthBarFill
@onready var health_bar_ghost: ColorRect = %HealthBarGhost


func set_health(health: int) -> void:
	var tween: Tween = get_tree().create_tween().set_parallel()
	
	tween.tween_property(
		self,
		"shader_health",
		float(health) / max_health,
		0.15
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		self,
		"shader_damage",
		float(health) / max_health,
		0.5
	).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)


func set_health_shader(value: float) -> void:
	health_bar_fill.set_instance_shader_parameter("health", value)
