class_name BossFurnaceIdleState
extends BossState


@export var idle_duration: float = 2.5

var _elapsed_time: float = 0.0


func _enter(_enemy: BossBase) -> void:
	_elapsed_time = 0.0
	if _enemy.animation_player.has_animation(&"idle"):
		_enemy.animation_player.play(&"idle")


func _process(_enemy: BossBase, _delta: float) -> void:
	_elapsed_time += _delta
	if _elapsed_time >= idle_duration / _enemy.blackboard.get("phase", 1):
		_enemy.change_state(_choose_state(_enemy))


func _choose_state(_enemy: BossBase) -> StringName:
	var phase: int = _enemy.blackboard.get("phase", 1)
	var last_state: StringName = _enemy.blackboard.get("last_state")

	if phase == 1:
		if last_state == "shooting":
			return &"running"
		else:
			return &"shooting"
	elif phase == 2:
		if last_state == "disabled":
			return &"shooting"
		elif last_state == "shooting":
			return &"shooting_missile"
		elif last_state == "shooting_missile" and randf() < 0.5:
			return &"going_to_summon_spot"
		else:
			return &"running"

	return &"shooting"
