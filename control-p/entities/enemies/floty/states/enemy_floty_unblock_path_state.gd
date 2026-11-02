class_name EnemyFlotyUnblockPathState
extends EnemyStateNode


@export var unblock_distance: float = 5.0
@export var unblock_speed: float = 5.0
@export var unblock_duration: float = 2.0

var _unblock_timer: float = 0.0
var _enemy: EnemyFloty


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	print("Entering unblock path state")
	print("Player in sight: ", _enemy.is_player_in_sight())
	_enemy.rotate_towards_player()
	_unblock_timer = 0.0

	var horizontal_direction: int = _choose_horizontal_direction()
	var velocity: Vector3 = Vector3(
			horizontal_direction,
			0,
			0
		).rotated(Vector3.UP, _enemy.rotation.y) * unblock_speed

	_enemy.velocity = velocity


func _exit_state() -> void:
	_unblock_timer = 0.0


func _state_physics_process(delta: float) -> void:
	_unblock_timer += delta
	if _unblock_timer >= unblock_duration:
		state_machine.change_state(&"chasing")
		return

	_enemy.tilt_towards_velocity(delta)
	_enemy.velocity = _enemy.velocity.move_toward(Vector3.ZERO, 0.05)
	_enemy.move_and_slide()


func _choose_horizontal_direction() -> int:
	var player: Player = _enemy.base.player
	if player.global_position.direction_to(_enemy.global_position).x > 0:
		return 1
	else:
		return -1
