class_name EnemyFlotyChasingState
extends EnemyStateNode


var _enemy: EnemyFloty


func _post_setup() -> void:
	_enemy = state_machine.enemy
