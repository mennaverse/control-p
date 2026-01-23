class_name NavAgentFinishedSensor
extends EnemySensor


func _process(_delta: float) -> void:
	enemy.blackboard.set_value(
		Blackboard.NAV_AGENT_FINISHED,
		enemy.nav_agent.is_navigation_finished()
	)
