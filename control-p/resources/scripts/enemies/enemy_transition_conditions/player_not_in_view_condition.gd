@tool
class_name PlayerNotInViewCondition
extends EnemyTransitionCondition


@export var distance_threshold: float = 100.0


func _evaluate(enemy: EnemyBase) -> bool:
	var in_view: bool = enemy.blackboard.get_value(
		Blackboard.PLAYER_IN_VIEW, false
	)
	
	var in_camera: bool = enemy.blackboard.get_value(
		Blackboard.PLAYER_IN_CAMERA, false
	)
	
	var reachable: bool = enemy.blackboard.get_value(
		Blackboard.PLAYER_REACHABLE, false
	)
	
	var distance: float = enemy.blackboard.get_value(
		Blackboard.PLAYER_DISTANCE, INF
	)
	
	var close_enough: bool = distance <= distance_threshold
	
	var player_reachable: bool = (in_view or in_camera or reachable) and close_enough
	
	return not player_reachable


func _required_sensors() -> Array[String]:
	return [EnemyBase.PLAYER_IN_VIEW_SENSOR]
