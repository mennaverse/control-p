class_name BossFurnaceShootingState
extends EnemyState


@export var sequence: Array[EnemyBulletType] = []
@export var fire_all_at_once: bool = false
@export var follow_y: bool = false
@export var fire_rate: float = 1.0
@export var bullet_speed: float = 10.0
@export var bullet_lifetime: float = 5.0

var _bullet_index: int = 0


func _enter(enemy: EnemyBase) -> void:
	if enemy.animation_player.has_animation(&"shooting"):
		enemy.animation_player.play(&"shooting")
	enemy._enter_shooting()


func _process(enemy: EnemyBase, delta: float) -> void:
	enemy._process_shooting(delta, _get_properties_for_shooting)


func _exit(enemy: EnemyBase) -> void:
	enemy._exit_shooting()


func _get_properties_for_shooting() -> Dictionary[String, Variant]:
	return {
		"bullet_type": get_bullet_type_for_index(_bullet_index),
		"fire_all_at_once": fire_all_at_once,
		"follow_y": follow_y,
		"fire_rate": fire_rate,
		"bullet_speed": bullet_speed,
		"bullet_lifetime": bullet_lifetime
	}


func get_bullet_type_for_index(index: int) -> EnemyBulletType:
	var types: Array[EnemyBulletType] = EnemyBulletManager.types
	_bullet_index += 1
	_bullet_index %= EnemyBulletManager.types.size()
	return types[index % types.size()]
