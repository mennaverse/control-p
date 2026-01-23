@tool
@abstract
class_name EnemyTransitionCondition
extends Resource


func _evaluate(_enemy: EnemyBase) -> bool:
	return false


func _required_sensors() -> Array[EnemySensor]:
	return []
