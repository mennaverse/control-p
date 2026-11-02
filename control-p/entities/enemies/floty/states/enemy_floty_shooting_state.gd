class_name EnemyFlotyShootingState
extends EnemyStateNode


@export var bullet_type: EnemyBulletType
@export var fire_rate: float = 1.0
@export var shots: int = 3

var _enemy: EnemyFloty
var _shots_fired: int = 0
var _fire_timer: float = 0.0


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	print("Entering shooting state")
	_shots_fired = 0
	_fire_timer = 0.0
	_enemy.velocity = Vector3.ZERO


func _exit_state() -> void:
	print("Exiting shooting state")
	_shots_fired = 0
	_fire_timer = 0.0


func _state_process(delta: float) -> void:
	if _fire_timer > 0.0:
		_fire_timer -= delta

	if _fire_timer <= 0.0:
		if _shots_fired < shots:
			_enemy.rotate_towards_player(true, true)
			_shots_fired += 1
			_enemy.shoot(bullet_type)
			_fire_timer = fire_rate
		elif not (_enemy.is_player_in_range() or _enemy.is_player_in_sight()):
			state_machine.change_state(&"chasing")
		else:
			state_machine.change_state(&"idle")
