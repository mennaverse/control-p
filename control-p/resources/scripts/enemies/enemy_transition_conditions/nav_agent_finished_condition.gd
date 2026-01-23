@tool
class_name NavAgentFinishedCondition
extends EnemyTransitionCondition


func _evaluate(enemy: EnemyBase) -> bool:
	var status: NavAgentFinishedSensor.NavStatus = enemy.blackboard.get_value(
		Blackboard.NAV_STATUS,
		NavAgentFinishedSensor.NavStatus.RUNNING
	)
	
	return (
			status == NavAgentFinishedSensor.NavStatus.REACHED
			or status == NavAgentFinishedSensor.NavStatus.FAILED
	)


func _required_sensors() -> Array[String]:
	return [EnemyBase.NAV_AGENT_FINISHED_SENSOR, EnemyBase.POSITION_SENSOR]
