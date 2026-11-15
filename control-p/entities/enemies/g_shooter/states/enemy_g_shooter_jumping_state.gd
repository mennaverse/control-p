class_name EnemyGShooterJumpingState
extends EnemyStateNode


@export var time_to_jump: float = 0.2
@export var time_to_shoot: float = 0.8
@export var speed: float = 4.0
@export var jump_force: float = 6.0
@export var should_move: bool = true

var _enemy: EnemyGShooter
var _jumped: bool = false
var _elapsed_time: float = 0.0
var _requested_rotation: float = 0.0
var _fire_rate: float = 1.0


func _post_setup() -> void:
	_enemy = state_machine.enemy
	should_move = _enemy.base.blackboard.get("should_move", true)
	_fire_rate = DifficultyManager.difficulty_info.get(DifficultyManager.FIRE_RATE, 1.0)


func _enter_state() -> void:
	_enemy.nav_agent.target_position = _enemy.base.player.global_position
	if should_move:
		_rotate_towards_path()
		if _enemy.animation_player.has_animation(&"jumping"):
			_enemy.animation_player.play(&"jumping")


func _exit_state() -> void:
	_jumped = false
	_elapsed_time = 0.0
	_requested_rotation = 0.0
	_enemy.velocity = Vector3.ZERO


func _state_process(_delta: float) -> void:
	if _requested_rotation != 0.0:
		var current_rotation: float = _enemy.rotation.y
		_enemy.rotation.y = lerp_angle(current_rotation, _requested_rotation, 0.2)
		if absf(_enemy.rotation.y - _requested_rotation) < 0.01:
			_enemy.rotation.y = _requested_rotation
			_requested_rotation = 0.0


func _state_physics_process(delta: float) -> void:
	_elapsed_time += delta

	if _jumped and _elapsed_time >= time_to_shoot / _fire_rate:
		state_machine.change_state(&"shooting")
		return

	if not _jumped and _elapsed_time >= time_to_jump:
		_elapsed_time = 0.0
		_jumped = true
		if _can_reach_player() and should_move:
			_jump()
		else:
			_stop_horizontal_movement()
			_rotate_towards_player()
	else:
		_enemy.update_fall()

	_enemy.move_and_slide()


func _can_reach_player() -> bool:
	if not _enemy.base.player:
		return false
	return _enemy.nav_agent.is_target_reachable()


func _jump() -> void:
	var next_path_position: Vector3 = _enemy.nav_agent.get_next_path_position()
	var direction: Vector3 = _enemy.global_position.direction_to(next_path_position)
	_enemy.velocity = direction * speed
	_enemy.velocity.y = jump_force


func _stop_horizontal_movement() -> void:
	_enemy.velocity.x = 0.0
	_enemy.velocity.z = 0.0


func _rotate_towards_path() -> void:
	var next_path_position: Vector3 = _enemy.nav_agent.get_next_path_position()
	var direction: Vector3 = _enemy.global_position.direction_to(next_path_position)
	direction.y = 0
	_requested_rotation = atan2(direction.x, direction.z)


func _rotate_towards_player() -> void:
	if not _enemy.base.player:
		return
	var direction: Vector3 = _enemy.global_position.direction_to(_enemy.base.player.global_position)
	direction.y = 0
	_requested_rotation = atan2(direction.x, direction.z)
