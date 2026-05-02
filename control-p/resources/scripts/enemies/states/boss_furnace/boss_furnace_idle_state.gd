class_name BossFurnaceIdleState
extends EnemyState


@export var idle_duration: float = 4.0

var _elapsed_time: float = 0.0


func _enter(_enemy: EnemyBase) -> void:
	_elapsed_time = 0.0
	if _enemy.animation_player.has_animation(&"idle"):
		_enemy.animation_player.play(&"idle")


func _process(_enemy: EnemyBase, _delta: float) -> void:
	_elapsed_time += _delta
	if _elapsed_time >= idle_duration:
		_enemy.change_state(&"shooting")
