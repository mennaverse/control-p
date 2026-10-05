extends GutTest

const DOOR_SCRIPT: GDScript = preload("res://entities/interactable_props/door/door.gd")

const TWO_KEY_DOOR: String = "door_gold door_emerald"

var _previous_checkpoint: CheckpointData
var _previous_triggered_events: Array
var _previous_states: Dictionary


func before_each() -> void:
	_previous_checkpoint = PlayerManager.checkpoint
	_previous_triggered_events = PlayerManager.triggered_events.duplicate()
	_previous_states = PlayerManager.states.duplicate()

	PlayerManager.checkpoint = null
	PlayerManager.triggered_events.clear()
	PlayerManager.states.clear()


func after_each() -> void:
	PlayerManager.checkpoint = _previous_checkpoint
	PlayerManager.triggered_events = _previous_triggered_events
	PlayerManager.states = _previous_states


func _make_door(_receivers: String) -> StaticBody3D:
	var receivers: Array[String] = []
	receivers.assign(_receivers.split(" ", false))

	var door: StaticBody3D = DOOR_SCRIPT.new()
	door.set("activatable", true)
	door.set("one_shot", true)
	door.set("speed", 1000.0)
	door.set("wait", 0.0)
	door.set("receivers", _receivers)
	door.set("receivers_array", receivers)
	door.set("required_activation_count", receivers.size())
	add_child_autoqfree(door)

	return door


func _make_key(_emitter: String, _door: StaticBody3D) -> Activator:
	var activator: Activator = Activator.new()
	activator.emitters = _emitter
	activator.targets = [_door]
	add_child_autoqfree(activator)

	return activator


func _is_open(_door: StaticBody3D) -> bool:
	return bool(_door.get("_is_open"))


func test_door_starts_closed() -> void:
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	assert_false(_is_open(door))


func test_door_stays_closed_with_a_single_key() -> void:
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	var gold: Activator = _make_key("door_gold", door)

	assert_true(gold.use())

	assert_false(_is_open(door))
	assert_eq(door.get("required_activation_count"), 1)
	assert_eq(PlayerManager.triggered_events, ["door_gold"])


func test_door_opens_with_both_keys() -> void:
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	var gold: Activator = _make_key("door_gold", door)
	var emerald: Activator = _make_key("door_emerald", door)

	gold.use()
	emerald.use()
	await wait_process_frames(2)

	assert_true(_is_open(door))
	assert_eq(PlayerManager.triggered_events, ["door_gold", "door_emerald"])


func test_restore_with_a_single_key_keeps_door_closed() -> void:
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	var gold: Activator = _make_key("door_gold", door)
	var emerald: Activator = _make_key("door_emerald", door)

	PlayerManager.triggered_events = ["door_gold"]
	PlayerManager.checkpoint = CheckpointData.new(100.0, Vector3.ZERO, Vector3.ZERO)
	PlayerManager.checkpoint.triggered_events = ["door_gold"]

	gold.restore_state()
	emerald.restore_state()
	await wait_process_frames(2)

	assert_false(_is_open(door))
	assert_eq(door.get("required_activation_count"), 1)


func test_second_key_opens_door_after_restore_with_a_single_key() -> void:
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	var gold: Activator = _make_key("door_gold", door)
	var emerald: Activator = _make_key("door_emerald", door)

	PlayerManager.triggered_events = ["door_gold"]
	PlayerManager.checkpoint = CheckpointData.new(100.0, Vector3.ZERO, Vector3.ZERO)
	PlayerManager.checkpoint.triggered_events = ["door_gold"]

	gold.restore_state()
	emerald.restore_state()

	assert_true(emerald.use())
	await wait_process_frames(2)

	assert_true(_is_open(door))
	assert_eq(PlayerManager.triggered_events, ["door_gold", "door_emerald"])


func test_restore_with_both_keys_starts_door_open() -> void:
	PlayerManager.triggered_events = ["door_gold", "door_emerald"]
	var door: StaticBody3D = _make_door(TWO_KEY_DOOR)
	var gold: Activator = _make_key("door_gold", door)
	var emerald: Activator = _make_key("door_emerald", door)

	gold.restore_state()
	emerald.restore_state()
	await wait_process_frames(2)

	assert_true(_is_open(door))
	assert_eq(door.get("required_activation_count"), 2)
