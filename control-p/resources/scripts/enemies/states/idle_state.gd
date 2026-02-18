class_name IdleState
extends EnemyState


enum ConditionStrategies {
	TIMER,
}




var player: Player = null
var _time: float = 0.0
var _period: float = 0.0


func _enter(enemy: EnemyBase) -> void:
	if not player:
		player = enemy.player

	if enemy.enemy_type.idle_condition_strategy == ConditionStrategies.TIMER:
		_period = enemy.enemy_type.idle_timer_wait_secs + randf_range(-enemy.enemy_type.idle_timer_random_diff, enemy.enemy_type.idle_timer_random_diff)
		_period = maxf(_period, 0.01)


func _process(enemy: EnemyBase, delta: float) -> void:
	if enemy.enemy_type.idle_condition_strategy == ConditionStrategies.TIMER:
		_process_timer(enemy, delta)


func _process_timer(enemy: EnemyBase, delta: float) -> void:
	_time += delta
	
	if _time > _period:
		_time = 0.0

		if _is_player_nearby(enemy):
			enemy.change_state(ShootingState)
		else:
			enemy.change_state(WanderingState)


func _is_player_nearby(enemy: EnemyBase) -> bool:
	if not player:
		return false
	
	var distance: float = enemy.global_position.distance_to(player.global_position)
	return distance <= enemy.enemy_type.detection_radius
