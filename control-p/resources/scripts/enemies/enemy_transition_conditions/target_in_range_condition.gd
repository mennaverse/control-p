@tool
class_name TargetInRangeCondition
extends EnemyTransitionCondition


func _evaluate(enemy: EnemyBase) -> bool:
	return enemy.blackboard.get_value(Blackboard.HAS_TARGET)


func _required_sensors() -> Array[String]:
	return [EnemyBase.TARGET_SENSOR]
