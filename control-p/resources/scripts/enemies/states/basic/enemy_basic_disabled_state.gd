class_name EnemyBasicDisabledState
extends EnemyState


func _init() -> void:
	name = &"disabled"


func _process(enemy: EnemyBase, _delta: float) -> void:
	if enemy.enabled:
		enemy.change_state(&"idle")
