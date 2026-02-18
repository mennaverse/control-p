class_name DisabledState
extends EnemyState


func _process(enemy: EnemyBase, _delta: float) -> void:
	if enemy.enabled:
		enemy.change_state(IdleState)
