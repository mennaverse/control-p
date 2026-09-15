class_name BossHealthContainer
extends PanelContainer


@export var boss: BossBase
@export var boss_name_label: Label
@export var health_bar_ghost: ColorRect
@export var health_bar_fill: ColorRect

var max_health: float = 100.0
var shader_health: float = 1.0:
	set(value):
		shader_health = value
		health_bar_fill.set_instance_shader_parameter("health", value)
var shader_damage: float = 1.0:
	set(value):
		shader_damage = value
		health_bar_ghost.set_instance_shader_parameter("health", value)


func setup(_boss: BossBase) -> void:
	boss = _boss
	boss.health.health_changed.connect(set_health)
	boss_name_label.text = boss.title_name

	max_health = boss.health.max_health
	shader_health = 0.0
	shader_damage = 0.0
	set_health(max_health)


func set_health(health: float) -> void:
	var tween: Tween = get_tree().create_tween().set_parallel(true)
	
	tween.tween_property(
		self,
		"shader_health",
		health / max_health,
		0.15
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		self,
		"shader_damage",
		health / max_health,
		0.5
	).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
