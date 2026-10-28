class_name BossFurnaceSummoningState
extends BossStateNode


@export var summon_scene: PackedScene
@export var summon_count: int = 5
@export var summon_distance: float = 5.0
@export var time_before_summon: float = 1.0
@export var summon_duration: float = 3.0

var _summon_timer: float = 0.0
var _summoned: bool = false
var obj: EnemyBossFurnace
var summon_audio: AudioReference


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace
	summon_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.FURNACE,
		AudioPath.SUMMON
	)


func _enter_state() -> void:
	if obj.animation_player.has_animation(&"summoning"):
		obj.animation_player.play(&"summoning")


func _exit_state() -> void:
	_summon_timer = 0.0
	_summoned = false


func _state_process(delta: float) -> void:
	_summon_timer += delta
	if _summon_timer >= time_before_summon and not _summoned:
		_summon()
		_summoned = true
	if _summon_timer >= time_before_summon + summon_duration:
		boss.change_state(&"waiting_summons_die")


func _summon() -> void:
	print("Summoning minions...")

	var enemy_group: EnemyGroup = EnemyGroup.new()
	enemy_group.summoned = true
	enemy_group.position = Vector3.ZERO

	for i in summon_count:
		var angle: float = (i / float(summon_count)) * TAU
		var spawn_distance: float = summon_distance
		var spawn_position: Vector3 = Vector3(
			cos(angle) * spawn_distance, 0, sin(angle) * spawn_distance
		)
		var summon_instance: Node3D = summon_scene.instantiate() as Node3D
		summon_instance.position = obj.global_position + spawn_position
		if summon_instance is EnemyGShooter:
			summon_instance.rotation.y = atan2(spawn_position.x, spawn_position.z) + PI
			summon_instance.base.order = i
			enemy_group.add_child(summon_instance)
	boss.blackboard.set("summon_group", enemy_group)
	obj.add_sibling(enemy_group)
	enemy_group.appear()
	AudioManager.play_audio_3d(summon_audio, obj.global_position)
