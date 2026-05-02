class_name BossFurnaceRunningState
extends EnemyState


func _enter(_enemy: EnemyBase) -> void:
	if _enemy.animation_player.has_animation(&"running"):
		_enemy.animation_player.play(&"running")
