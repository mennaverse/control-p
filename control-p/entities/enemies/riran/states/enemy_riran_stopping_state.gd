class_name EnemyRiranStoppingState
extends EnemyStateNode


const STOPPING_ANIMATION: String = "stopping"
const CONTINUE_TIME_THRESHOLD: float = 0.6

var _enemy: EnemyRiran
var _elapsed_time: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy as EnemyRiran


func _enter_state() -> void:
	_elapsed_time = 0.0
	_enemy.velocity = Vector3.ZERO
	if _enemy.animation_player.has_animation(STOPPING_ANIMATION):
		_enemy.animation_player.play(STOPPING_ANIMATION)


func _state_process(_delta: float) -> void:
	_elapsed_time += _delta

	if _elapsed_time >= CONTINUE_TIME_THRESHOLD:
		_elapsed_time = 0.0
		state_machine.change_state(&"idle")
		return


func _state_physics_process(_delta: float) -> void:
	_enemy.update_fall()
	_enemy.move_and_slide()
