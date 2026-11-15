class_name EnemyAgnomalisExpandingState
extends EnemyStateNode


@export var time_to_expand: float = 2.0

var _enemy: EnemyAgnomalis
var _elapsed_time: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	_enemy.animation_player.play(&"expanding")
	_enemy.vulnerable = true


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= time_to_expand:
		_elapsed_time = 0.0
		state_machine.change_state(&"charging")
