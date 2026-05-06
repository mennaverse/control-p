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
	if _elapsed_time >= idle_duration:
		if _enemy.blackboard.get("idle_from_shooting", false):
			_enemy.blackboard.set("idle_from_shooting", false)
			_enemy.change_state(&"running")
		else:
			_enemy.change_state(&"shooting")
