class_name EnemyRiranRunningState
extends EnemyStateNode


const RUNNING_ANIMATION: String = "running"
const RESET_TARGET_TIME_THRESHOLD: float = 0.5
const CONTINUE_TIME_THRESHOLD: float = 0.6

@export var speed: float = 7.0

var _enemy: EnemyRiran
var _repath_time: float = 0.0
var _reached_time: float = 0.0
var _unreachable_time: float = 0.0
var _target_reached: bool = false
var _target_rotation_y: float = 0.0
var _move_direction: Vector3 = Vector3.ZERO


func _post_setup() -> void:
	_enemy = state_machine.enemy as EnemyRiran


func _enter_state() -> void:
	_repath_time = 0.0
	_reached_time = 0.0
	_unreachable_time = 0.0
	_target_reached = false
	_target_rotation_y = _enemy.rotation.y

	_recalculate_target()
	if not _can_reach_player():
		state_machine.change_state(&"idle")
		return

	if _enemy.animation_player.has_animation(RUNNING_ANIMATION):
		_enemy.animation_player.play(RUNNING_ANIMATION)


func _exit_state() -> void:
	_repath_time = 0.0
	_reached_time = 0.0
	_unreachable_time = 0.0
	_move_direction = Vector3.ZERO


func _state_process(_delta: float) -> void:
	if _target_reached:
		return

	_enemy.rotation.y = lerp_angle(_enemy.rotation.y, _target_rotation_y, 0.1)


func _state_physics_process(delta: float) -> void:
	if _target_reached:
		_reached_time += delta

		if _reached_time >= CONTINUE_TIME_THRESHOLD:
			state_machine.change_state(&"stopping")
			return
	else:
		_repath_time += delta

		if _repath_time >= RESET_TARGET_TIME_THRESHOLD:
			_repath_time = 0.0
			_recalculate_target()

		if _can_reach_player():
			_unreachable_time = 0.0
		else:
			_unreachable_time += delta

			if _unreachable_time >= CONTINUE_TIME_THRESHOLD:
				state_machine.change_state(&"stopping")
				return

	_enemy.velocity.x = _move_direction.x * speed
	_enemy.velocity.z = _move_direction.z * speed

	_enemy.update_fall()
	_enemy.move_and_slide()


func _recalculate_target() -> void:
	if not _enemy.base.player:
		return

	_enemy.nav_agent.target_position = _enemy.base.player.global_position
	var next_path_position: Vector3 = _enemy.nav_agent.get_next_path_position()
	var direction: Vector3 = _enemy.global_position.direction_to(next_path_position)
	_target_rotation_y = atan2(direction.x, direction.z)

	if _enemy.nav_agent.is_target_reached():
		_target_reached = true
		_reached_time = 0.0
		_move_direction = Vector3.ZERO
		return

	direction.y = 0.0
	_move_direction = direction.normalized()


func _can_reach_player() -> bool:
	if not _enemy.base.player:
		return false
	return _enemy.nav_agent.is_target_reachable()

