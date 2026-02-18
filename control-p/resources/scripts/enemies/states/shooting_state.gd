class_name ShootingState
extends EnemyState

func _enter(enemy: EnemyBase) -> void:
	enemy._enter_shooting()

func _process(enemy: EnemyBase, delta: float) -> void:
	enemy._process_shooting(delta)

func _exit(enemy: EnemyBase) -> void:
	enemy._exit_shooting()
