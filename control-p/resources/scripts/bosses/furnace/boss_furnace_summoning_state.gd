class_name BossFurnaceSummoningState
extends BossState


@export var summon_scene: PackedScene
@export var summon_count: int = 3
@export var time_before_summon: float = 1.0
@export var summon_duration: float = 3.0

var _summon_timer: float = 0.0
var _summoned: bool = false


func _enter(_enemy: BossBase) -> void:
	if _enemy.animation_player.has_animation(&"summoning"):
		_enemy.animation_player.play(&"summoning")


func _process(_enemy: BossBase, _delta: float) -> void:
	_summon_timer += _delta
	if _summon_timer >= time_before_summon and not _summoned:
		_summon(_enemy)
		_summoned = true

	if _summon_timer >= time_before_summon + summon_duration:
		_enemy.change_state(&"waiting_summons_die")


func _summon(_enemy: BossBase) -> void:
	print("Summoning minions...")

	var enemy_group: EnemyGroup = EnemyGroup.new()
	enemy_group.position = Vector3.ZERO

	for i in summon_count:
		var angle: float = (i / float(summon_count)) * TAU
		var spawn_distance: float = 3.0
		var spawn_position: Vector3 = Vector3(
			cos(angle) * spawn_distance,
			0,
			sin(angle) * spawn_distance
		)

		var summon_instance: Node3D = summon_scene.instantiate() as Node3D
		summon_instance.position = _enemy.global_position + spawn_position

		if summon_instance is EnemyFurnaceShooter:
			summon_instance.rotation.y = atan2(spawn_position.x, spawn_position.z) + PI
			enemy_group.add_child(summon_instance)

	_enemy.blackboard.set("summon_group", enemy_group)
	_enemy.get_parent().add_child(enemy_group)
	enemy_group.appear()
