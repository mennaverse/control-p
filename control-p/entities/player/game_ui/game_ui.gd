class_name GameUI
extends Control


@export var ammo_containers: Array[AmmoContainer] = []

var shader_health: float = 1.0:
	set(value):
		shader_health = value
		health_bar_fill.material.set_shader_parameter("health", value)
var shader_damage: float = 1.0:
	set(value):
		shader_damage = value
		health_bar_ghost.material.set_shader_parameter("health", value)
var max_health: float

@onready var health_bar_fill: ColorRect = %HealthBarFill
@onready var health_bar_ghost: ColorRect = %HealthBarGhost


func set_health(health: float) -> void:
	var tween: Tween = get_tree().create_tween().set_parallel()
	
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


func set_ammo(bullet_type: BulletType, amount: int) -> void:
	for ac in ammo_containers:
		if ac.bullet_type == bullet_type:
			ac.set_ammo(amount)
			return


func set_bullet_type(bullet_type: BulletType) -> void:
	var idx: int = BulletManager.types.find(bullet_type)
	for ac in ammo_containers:
		ac.set_selected(false)	

	ammo_containers[idx].set_selected(true)
	ammo_containers[idx].set_ammo(bullet_type.remaining_ammo)
