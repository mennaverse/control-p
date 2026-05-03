class_name BossFurnaceShootingState
extends BossState


@export var sequence: Array[EnemyBulletType] = []
@export var fire_all_at_once: bool = false
@export var follow_y: bool = false
@export var fire_rate: float = 0.3
@export var bullet_speed: float = 10.0
@export var bullet_lifetime: float = 5.0

var _bullet_index: int = 0
var _shoot_fire_timer: float = 0.0


func _enter(enemy: BossBase) -> void:
	if enemy.animation_player.has_animation(&"shooting"):
		enemy.animation_player.play(&"shooting")
	enemy._enter_shooting()


func _process(enemy: BossBase, delta: float) -> void:
	if not enemy.player:
		return

	var target_pos: Vector3 = enemy.player.global_position
	if not follow_y:
		target_pos.y = enemy.global_position.y

	enemy._shoot_muzzle_container.look_at(target_pos)

	_shoot_fire_timer += delta
	if _shoot_fire_timer >= fire_rate:
		_shoot_fire_timer = 0.0
		var furnace: EnemyBossFurnace = enemy as EnemyBossFurnace
		furnace.request_rotation_towards_player()
		enemy._shoot(_get_properties_for_shooting())
		if _bullet_index >= sequence.size():
			enemy.blackboard.set("idle_from_shooting", true)
			enemy.change_state(&"idle")


func _exit(enemy: BossBase) -> void:
	_bullet_index = 0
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
	var types: Array[EnemyBulletType] = sequence
	_bullet_index += 1
	return types[index % types.size()]
