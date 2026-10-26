class_name BossFurnaceShootingState
extends BossStateNode


@export var sequence: Array[EnemyBulletType] = []
@export var fire_all_at_once: bool = false
@export var follow_y: bool = false
@export var fire_rate: float = 0.2
@export var bullet_speed: float = 10.0
@export var bullet_lifetime: float = 5.0

var _bullet_index: int = 0
var _shoot_fire_timer: float = 0.0
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	if obj.animation_player.has_animation(&"shooting"):
		obj.animation_player.play(&"shooting")


func _exit_state() -> void:
	_bullet_index = 0


func _state_process(delta: float) -> void:
	if not boss.player: return
	_shoot_fire_timer += delta
	if _shoot_fire_timer >= fire_rate:
		_shoot_fire_timer = 0.0
		obj.request_rotation_towards_player()
		obj._shoot_at_player(get_bullet_type_for_index(_bullet_index))
		if _bullet_index >= sequence.size():
			boss.change_state(&"idle")


func get_bullet_type_for_index(index: int) -> EnemyBulletType:
	var types: Array[EnemyBulletType] = sequence
	_bullet_index += 1
	return types[index % types.size()]
