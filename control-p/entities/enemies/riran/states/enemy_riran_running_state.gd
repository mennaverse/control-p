class_name EnemyRiranRunningState
extends EnemyStateNode


const RUNNING_ANIMATION: String = "running"
const RESET_TARGET_TIME_THRESHOLD: float = 0.5
const CONTINUE_TIME_THRESHOLD: float = 0.6

@export var speed: float = 10.0

var _enemy: EnemyRiran
var _elapsed_time: float = 0.0
var _target_reached: bool = false
var _target_rotation_y: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy as EnemyRiran


func _enter_state() -> void:
	_elapsed_time = 0.0
	_target_reached = false
	_target_rotation_y = _enemy.rotation.y
	if _enemy.animation_player.has_animation(RUNNING_ANIMATION):
		_enemy.animation_player.play(RUNNING_ANIMATION)


func _state_process(_delta: float) -> void:
	if _target_reached:
		return

	_enemy.rotation.y = lerp_angle(_enemy.rotation.y, _target_rotation_y, 0.1)


func _state_physics_process(_delta: float) -> void:
	_elapsed_time += _delta

	if not _can_reach_player():
		_elapsed_time = 0.0
		state_machine.change_state(&"stopping")
		return

	if not _target_reached and _elapsed_time >= RESET_TARGET_TIME_THRESHOLD:
		_elapsed_time = 0.0
		_recalculate_target()

	if _target_reached and _elapsed_time >= CONTINUE_TIME_THRESHOLD:
		_elapsed_time = 0.0
		_target_reached = false
		state_machine.change_state(&"stopping")
		return

	_enemy.update_fall()
	_enemy.move_and_slide()


func _recalculate_target() -> void:
	_enemy.nav_agent.target_position = _enemy.base.player.global_position
	var next_path_position: Vector3 = _enemy.nav_agent.get_next_path_position()
	var direction: Vector3 = _enemy.global_position.direction_to(next_path_position)
	_target_rotation_y = atan2(direction.x, direction.z)
	if _enemy.nav_agent.is_target_reached():
		_target_reached = true
	else:
		_enemy.velocity = direction * speed


func _can_reach_player() -> bool:
	if not _enemy.base.player:
		return false
	return _enemy.nav_agent.is_target_reachable()

