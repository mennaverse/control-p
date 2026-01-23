@tool
class_name NavAgentFinishedCondition
extends EnemyTransitionCondition


func _evaluate(enemy: EnemyBase) -> bool:
	return enemy.blackboard.get_value(Blackboard.NAV_AGENT_FINISHED)


func _required_sensors() -> Array[EnemySensor]:
	return [NavAgentFinishedSensor.new()]
