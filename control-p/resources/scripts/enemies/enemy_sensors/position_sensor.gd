class_name PositionSensor
extends EnemySensor


func _ready() -> void:
	enemy.blackboard.set_value(Blackboard.INITIAL_POSITION, enemy.global_position)
