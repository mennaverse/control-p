class_name EnemyRiranIdleState
extends EnemyStateNode


const IDLE_ANIMATION: String = "idle"
const RESET_TIME_THRESHOLD: float = 2.0

var _enemy: EnemyRiran
var _elapsed_time: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy as EnemyRiran


func _enter_state() -> void:
	if _enemy.animation_player.has_animation(IDLE_ANIMATION):
		_enemy.animation_player.play(IDLE_ANIMATION)


func _state_process(_delta: float) -> void:
	_elapsed_time += _delta

	if _elapsed_time >= RESET_TIME_THRESHOLD:
		_elapsed_time = 0.0
		# if _enemy.nav_agent.is_target_reachable():
		state_machine.change_state(&"running")



func _state_physics_process(_delta: float) -> void:
	_enemy.update_fall()
	_enemy.move_and_slide()
