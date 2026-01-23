class_name Blackboard
extends Resource


const TARGET: String = "target"
const HAS_TARGET: String = "has_target"
const LAST_SEEN_POSITION: String = "last_seen_position"
const TIME_CYCLE: String = "time_cycle"
const TIME_PERIOD: String = "time_period"
const INITIAL_POSITION: String = "initial_position"
const NAV_STATUS: String = "nav_status"
const WANDER_ORIGIN: String = "wander_origin"


var _data: Dictionary = {}


func set_value(key: String, value: Variant) -> void:
	_data[key] = value


func get_value(key: String, default: Variant = null) -> Variant:
	return _data.get(key, default)


func has(key: String) -> bool:
	return _data.has(key)
