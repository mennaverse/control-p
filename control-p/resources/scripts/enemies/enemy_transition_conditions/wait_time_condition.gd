@tool
class_name WaitTimeCondition
extends EnemyTransitionCondition


@export var wait_secs: float = 3.0
@export var random_diff: float = 0.0

var _last_time: float = 0.0


func _evaluate(enemy: EnemyBase) -> bool:
	var current_time: float = enemy.blackboard.get_value(Blackboard.TIME_CYCLE, 0.0)
	var wrapped: float = current_time < _last_time
	
	_last_time = current_time
	return wrapped


func _required_sensors() -> Array[String]:
	return [EnemyBase.TIME_SENSOR]
