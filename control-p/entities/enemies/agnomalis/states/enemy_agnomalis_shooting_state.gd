class_name EnemyAgnomalisShootingState
extends EnemyStateNode


@export var secs_to_shoot: float = 0.5
@export var times_to_shoot: int = 3
@export var bullet_type: EnemyBulletType

var _enemy: EnemyAgnomalis
var _elapsed_time: float = 0.0
var _shots_fired: int = 0
var _diff_fire_rate_multiplier: float = 1.0


func _post_setup() -> void:
	_enemy = state_machine.enemy
	_diff_fire_rate_multiplier = DifficultyManager.difficulty_info.get(DifficultyManager.FIRE_RATE)


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= secs_to_shoot / _diff_fire_rate_multiplier:
		_elapsed_time = 0.0
		_shots_fired += 1

		_enemy.animation_player.play(&"shooting")
		_enemy.shoot(bullet_type)

		if _shots_fired >= times_to_shoot:
			_shots_fired = 0
			var last_state: String = _enemy.base.blackboard.get("last_state", "")
			if last_state == "idle":
				state_machine.change_state(&"idle_2")
			else:
				state_machine.change_state(&"expanding")
