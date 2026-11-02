class_name EnemyFlotyChasingState
extends EnemyStateNode


@export var chase_speed: float = 5.0
@export var chase_duration: float = 2.0

var _enemy: EnemyFloty
var _chase_timer: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	_chase_timer = 0.0
	print("Entering chase state")
	print("Player in sight: ", _enemy.is_player_in_sight())
	if not _enemy.is_player_in_sight():
		state_machine.change_state(&"unblock_path")
		return

	_enemy.rotate_towards_player()
	var direction: Vector3 = _enemy.global_position.direction_to(_enemy.base.player.global_position)
	direction.y = 0
	_enemy.velocity = direction * chase_speed


func _state_process(delta: float) -> void:
	_chase_timer += delta
	if _chase_timer >= chase_duration:
		state_machine.change_state(&"idle")
		return


func _state_physics_process(delta: float) -> void:
	_enemy.tilt_towards_velocity(delta)
	_enemy.velocity = _enemy.velocity.move_toward(Vector3.ZERO, 0.05)
	_enemy.move_and_slide()
