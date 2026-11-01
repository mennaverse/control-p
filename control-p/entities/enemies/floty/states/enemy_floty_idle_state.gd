class_name EnemyFlotyIdleState
extends EnemyStateNode


@export var duration: float = 2.5

var _time_elapsed: float = 0.0
var _enemy: EnemyFloty


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	_time_elapsed = 0.0
	print("Entering idle state")
	print("Player in sight: ", _enemy.is_player_in_sight())
	if _enemy.animation_player and _enemy.animation_player.has_animation(&"idle"):
		_enemy.animation_player.play(&"idle")


func _exit_state() -> void:
	_time_elapsed = 0.0


func _state_process(delta: float) -> void:
	_time_elapsed += delta
	if _time_elapsed >= duration:
		print("Player in sight: ", _enemy.is_player_in_sight())
		if _enemy.is_player_in_sight() and _enemy.is_player_in_range():
			state_machine.change_state(&"shooting")
		else:
			state_machine.change_state(&"chasing")
