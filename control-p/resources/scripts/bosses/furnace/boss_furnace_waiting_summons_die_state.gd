class_name BossFurnaceWaitingSummonsDieState
extends BossState


@export var enemy_bullet_type: EnemyBulletType
@export var fire_rate: float = 0.5
@export var rotation_speed: float = 1.5

var _elapsed_time: float = 0.0


func _enter(_enemy: BossBase) -> void:
	var summon_group: EnemyGroup = _enemy.blackboard.get("summon_group")
	if summon_group and summon_group.is_inside_tree():
		summon_group.finished.connect(_on_summon_group_finished.bind(_enemy))
		_enemy.animation_player.play(&"running")
	else:
		_on_summon_group_finished(_enemy)


func _physics_process(_enemy: BossBase, _delta: float) -> void:
	_elapsed_time += _delta
	if _elapsed_time >= fire_rate:
		_elapsed_time = 0.0
		var enemy: EnemyBossFurnace = _enemy as EnemyBossFurnace
		enemy._shoot_forward(enemy_bullet_type)
		
	_enemy.rotate_y(deg_to_rad(rotation_speed))
	


func _exit(_enemy: BossBase) -> void:
	var summon_group: EnemyGroup = _enemy.blackboard.get("summon_group")
	if summon_group and summon_group.is_inside_tree():
		summon_group.finished.disconnect(_on_summon_group_finished.bind(_enemy))

	_enemy.blackboard.erase("summon_group")


func _on_summon_group_finished(_enemy: BossBase) -> void:
	_enemy.change_state(&"idle")
