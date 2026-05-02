class_name EnemyBasicIdleState
extends EnemyState


enum ConditionStrategies {
	TIMER,
}

@export var condition_strategy: ConditionStrategies = ConditionStrategies.TIMER
@export var timer_wait_secs: float = 3.0
@export var timer_random_diff: float = 1.0

var player: Player = null
var _time: float = 0.0
var _period: float = 0.0


func _init() -> void:
	name = &"idle"


func _enter(enemy: EnemyBase) -> void:
	if not player:
		player = enemy.player

	if condition_strategy == ConditionStrategies.TIMER:
		_period = timer_wait_secs + randf_range(-timer_random_diff, timer_random_diff)
		_period = maxf(_period, 0.01)


func _process(enemy: EnemyBase, delta: float) -> void:
	if condition_strategy == ConditionStrategies.TIMER:
		_process_timer(enemy, delta)


func _process_timer(enemy: EnemyBase, delta: float) -> void:
	_time += delta
	
	if _time > _period:
		_time = 0.0

		if _is_player_nearby(enemy):
			enemy.change_state(&"shooting")
		else:
			enemy.change_state(&"wandering")


func _is_player_nearby(enemy: EnemyBase) -> bool:
	if not player:
		return false
	
	var distance: float = enemy.global_position.distance_to(player.global_position)
	return distance <= enemy.enemy_type.detection_radius
