class_name BossFurnaceDisabledState
extends EnemyState


@export var time_to_recover: float = 5.0

var _elapsed_time: float = 0.0


func _enter(_enemy: EnemyBase) -> void:
	if _enemy.animation_player.has_animation(&"disabled"):
		_enemy.animation_player.play(&"disabled")
	_elapsed_time = 0.0


func _process(_enemy: EnemyBase, delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= time_to_recover:
		_enemy.change_state(&"idle")
