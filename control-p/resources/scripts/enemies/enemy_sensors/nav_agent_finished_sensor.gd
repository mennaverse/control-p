class_name NavAgentFinishedSensor
extends EnemySensor


enum NavStatus {
	RUNNING,
	REACHED,
	FAILED,
}


func _ready() -> void:
	await enemy.ready
	
	enemy.blackboard.set_value(Blackboard.NAV_STATUS, NavStatus.RUNNING)
	enemy.nav_agent.target_reached.connect(_on_reached)
	enemy.nav_agent.navigation_finished.connect(_on_failed)


func _on_reached() -> void:
	enemy.blackboard.set_value(Blackboard.NAV_STATUS, NavStatus.REACHED)


func _on_failed() -> void:
	enemy.blackboard.set_value(Blackboard.NAV_STATUS, NavStatus.FAILED)
