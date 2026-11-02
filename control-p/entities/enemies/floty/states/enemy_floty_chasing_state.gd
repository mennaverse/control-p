class_name EnemyFlotyChasingState
extends EnemyStateNode


@export var chase_velocity_multiplier: float = 5.0
@export var chase_speed: float = 5.0
@export var chase_duration: float = 2.0

var _enemy: EnemyFloty
var _chase_timer: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	_chase_timer = 0.0

	if not _enemy.is_player_in_sight():
		state_machine.change_state(&"unblock_path")
		return

	if _enemy.is_player_in_range():
		state_machine.change_state(&"idle")
		return

	_enemy.base.blackboard.erase(EnemyFloty.UNBLOCK_DIRECTION_KEY)

	_enemy.rotate_towards_player()
	_enemy.start_follow_velocity()
	var direction: Vector3 = _enemy.global_position.direction_to(_enemy.base.player.global_position)
	direction.y = 0
	_enemy.velocity = direction * chase_speed


func _exit_state() -> void:
	_enemy.stop_follow_velocity()


func _state_process(delta: float) -> void:
	_chase_timer += delta
	if _chase_timer >= chase_duration:
		state_machine.change_state(&"idle")
		return


func _state_physics_process(delta: float) -> void:
	_enemy.velocity = _enemy.velocity.move_toward(Vector3.ZERO, chase_velocity_multiplier * delta)
	_enemy.move_and_slide()
