class_name EnemyAgnomalisShootingChargedState
extends EnemyStateNode


@export var time_to_retract: float = 3.0
@export var times_to_shoot: int = 9
@export var bullet_type: EnemyBulletType

var _enemy: EnemyAgnomalis
var _elapsed_time: float = 0.0
var _shots_fired: int = 0
var _diff_fire_rate_multiplier: float = 1.0


func _post_setup() -> void:
	_enemy = state_machine.enemy
	_diff_fire_rate_multiplier = DifficultyManager.difficulty_info.get(DifficultyManager.FIRE_RATE)


func _enter_state() -> void:
	_enemy.vulnerable = true


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= time_to_retract / times_to_shoot / _diff_fire_rate_multiplier:
		_elapsed_time = 0.0
		_shots_fired += 1
		_enemy.shoot(bullet_type)
		if _enemy.animation_player.has_animation(&"shooting_charged"):
			_enemy.animation_player.play(&"shooting_charged")

		if _shots_fired >= times_to_shoot:
			_shots_fired = 0
			state_machine.change_state(&"retracting")
