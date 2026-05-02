class_name EnemyBasicShootingState
extends EnemyState


@export var bullet_type: EnemyBulletType
@export var fire_all_at_once: bool = false
@export var follow_y: bool = false
@export var fire_rate: float = 1.0
@export var bullet_speed: float = 10.0
@export var bullet_lifetime: float = 5.0


func _init() -> void:
	name = &"shooting"


func _enter(enemy: EnemyBase) -> void:
	enemy._enter_shooting()


func _process(enemy: EnemyBase, delta: float) -> void:
	enemy._process_shooting(delta, _get_properties_for_shooting)


func _exit(enemy: EnemyBase) -> void:
	enemy._exit_shooting()


func _get_properties_for_shooting() -> Dictionary[String, Variant]:
	return {
		"bullet_type": bullet_type,
		"fire_all_at_once": fire_all_at_once,
		"follow_y": follow_y,
		"fire_rate": fire_rate,
		"bullet_speed": bullet_speed,
		"bullet_lifetime": bullet_lifetime
	}
