class_name TimeSensor
extends EnemySensor


@export var period: float = 3.0
@export var start_offset: float = 0.0


var _time: float = 0.0


func _ready() -> void:
	enemy.blackboard.set_value(Blackboard.TIME_PERIOD, period)
	_time = start_offset


func _process(delta: float) -> void:
	_time = wrapf(_time + delta, 0.0, period)
	enemy.blackboard.set_value(Blackboard.TIME_CYCLE, _time)
