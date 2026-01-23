class_name TimeSensor
extends EnemySensor


@export var base_period: float = 3.0
@export var random_diff: float = 1.0


var _period: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	enemy.blackboard.set_value(Blackboard.TIME_PERIOD, _period)
	_reset_period()


func _process(delta: float) -> void:
	_time += delta
	if _time >= _period:
		_time = 0.0
		_reset_period()
	
	enemy.blackboard.set_value(Blackboard.TIME_CYCLE, _time)


func _reset_period() -> void:
	_period = base_period + randf_range(-random_diff, random_diff)
	_period = maxf(_period, 0.01)
