class_name BossFurnaceWaitingSummonsDieState
extends BossStateNode


@export var enemy_bullet_type: EnemyBulletType
@export var fire_rate: float = 0.3
@export var rotation_speed: float = 1.5

var _elapsed_time: float = 0.0
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	var summon_group: EnemyGroup = boss.blackboard.get("summon_group")
	if summon_group and summon_group.is_inside_tree():
		summon_group.finished.connect(_on_summon_group_finished)
		obj.animation_player.play(&"running")
	else:
		_on_summon_group_finished()


func _exit_state() -> void:
	var summon_group: EnemyGroup = boss.blackboard.get("summon_group")
	if summon_group and summon_group.is_inside_tree():
		summon_group.finished.disconnect(_on_summon_group_finished)
	boss.blackboard.erase("summon_group")


func _state_physics_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= fire_rate:
		_elapsed_time = 0.0
		obj._shoot_forward(enemy_bullet_type)
	obj.rotate_y(deg_to_rad(rotation_speed))


func _on_summon_group_finished() -> void:
	boss.change_state(&"idle")
