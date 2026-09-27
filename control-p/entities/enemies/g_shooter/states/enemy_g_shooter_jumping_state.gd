class_name EnemyGShooterJumpingState
extends EnemyStateNode


@export var time_to_jump: float = 0.2
@export var time_to_shoot: float = 0.8
@export var speed: float = 0.5
@export var jump_force: float = 6.0

var _enemy: EnemyGShooter
var _jumped: bool = false
var _elapsed_time: float = 0.0
var _requested_rotation: float = 0.0


func _enter_state() -> void:
	_enemy = state_machine.enemy
	_enemy.nav_agent.target_position = _enemy.base.player.global_position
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
	if _elapsed_time >= time_to_jump and not _jumped:
		_elapsed_time = 0.0
		_jumped = true
		if _can_reach_player():
			_jump()
		else:
			_enemy.velocity = Vector3.ZERO
			_rotate_towards_player()
	elif _elapsed_time >= time_to_shoot and _jumped:
		state_machine.change_state(&"shooting")

	if not _enemy.is_on_floor():
		_enemy.velocity.y -= _enemy.gravity
	_enemy.move_and_slide()


func _can_reach_player() -> bool:
	if not _enemy.base.player:
		return false
	var path: PackedVector3Array = _enemy.nav_agent.get_current_navigation_path()
	return not path.is_empty()


func _jump() -> void:
	var next_path_position: Vector3 = _enemy.nav_agent.get_next_path_position()
	var direction: Vector3 = _enemy.global_position.direction_to(next_path_position)
	_enemy.velocity = direction * speed
	_enemy.velocity.y = jump_force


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
