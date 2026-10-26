class_name EnemyAgnomalisIdleState
extends EnemyStateNode


@export var time_to_shoot: float = 1.0

var _enemy: EnemyAgnomalis
var _elapsed_time: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	if _enemy.animation_player.has_animation(&"idle"):
		_enemy.animation_player.play(&"idle")


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= time_to_shoot:
		_elapsed_time = 0.0

		var last_state: String = _enemy.base.blackboard.get("last_state", "")
		if last_state == "shooting":
			state_machine.change_state(&"shooting_2")
		else:
			state_machine.change_state(&"shooting")
