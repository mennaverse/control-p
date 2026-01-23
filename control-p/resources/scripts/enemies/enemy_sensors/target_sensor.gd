class_name TargetSensor
extends EnemySensor


@export var view_range: float = 12.0
@export var lose_range: float = 15.0


func _process(_delta: float) -> void:
	var target: Player = _find_target()
	
	enemy.blackboard.set_value(Blackboard.HAS_TARGET, not not target)
	enemy.blackboard.set_value(Blackboard.TARGET, target)
	if target:
		enemy.blackboard.set_value(Blackboard.LAST_SEEN_POSITION, target.global_position)


func _find_target() -> Player:
	var player: Player = get_tree().get_first_node_in_group("player")
	if not player:
		return null
	
	if enemy.global_position.distance_to(player.global_position) <= view_range:
		return player
	
	return null
