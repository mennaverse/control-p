class_name EnemyFlotyUnblockPathState
extends EnemyStateNode


@export var unblock_velocity_multiplier: float = 5.0
@export var unblock_speed: float = 8.0
@export var unblock_duration: float = 2.0

var _orbiting: bool = false
var _unblock_timer: float = 0.0
var _enemy: EnemyFloty


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	_unblock_timer = 0.0

	var blackboard: Dictionary = _enemy.base.blackboard
	var direction_key: StringName = EnemyFloty.UNBLOCK_DIRECTION_KEY
	var dodge_direction: Vector3 = blackboard.get(direction_key, Vector3.ZERO)
	var is_dodging: bool = blackboard.get(EnemyFloty.UNBLOCK_IS_DODGING_KEY, false)

	if _enemy.is_player_in_sight() and not is_dodging:
		state_machine.change_state(&"chasing")
		return

	_orbiting = not (is_dodging and not dodge_direction.is_zero_approx())
	blackboard.erase(EnemyFloty.UNBLOCK_IS_DODGING_KEY)
	blackboard.erase(direction_key)

	var target_direction: Vector3
	if _orbiting:
		target_direction = _get_orbit_direction()
	else:
		target_direction = dodge_direction

	_enemy.velocity = target_direction * unblock_speed
	_enemy.rotate_towards_player()
	_enemy.start_follow_velocity()


func _exit_state() -> void:
	_unblock_timer = 0.0
	_enemy.stop_follow_velocity()
	_enemy.rotate_towards_player()


func _state_physics_process(delta: float) -> void:
	_unblock_timer += delta
	if _unblock_timer >= unblock_duration:
		state_machine.change_state(&"chasing")
		return

	_enemy.velocity = _enemy.velocity.move_toward(
		Vector3.ZERO,
		unblock_velocity_multiplier * delta
	)
	_enemy.move_and_slide()


func _get_orbit_direction() -> Vector3:
	var side_key: StringName = EnemyFloty.UNBLOCK_ORBIT_SIDE_KEY
	var side: int = int(_enemy.base.blackboard.get(side_key, 0))

	if side == 0:
		side = 1 if randf() < 0.5 else -1
		_enemy.base.blackboard.set(side_key, side)

	var radial: Vector3 = _enemy.global_position - _enemy.base.player.global_position
	radial.y = 0.0
	if radial.is_zero_approx():
		radial = Vector3.FORWARD

	return radial.normalized().cross(Vector3.UP) * side
	
