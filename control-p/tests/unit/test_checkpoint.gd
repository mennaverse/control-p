extends GutTest

const PlayerScript: GDScript = preload("res://entities/player/player.gd")


var _previous_checkpoint: CheckpointData
var _previous_triggered_events: Array
var _previous_enemy_groups_defeated: Array
var _previous_upgrades: Array[Upgrade]
var _previous_states: Dictionary
var _previous_scene_id: String

var pivot: Marker3D
var checkpoint: Checkpoint
var player: Player
var player_health: HealthComponent


func before_each() -> void:
	_previous_checkpoint = PlayerManager.checkpoint
	_previous_triggered_events = PlayerManager.triggered_events.duplicate()
	_previous_enemy_groups_defeated = PlayerManager.enemy_groups_defeated.duplicate()
	_previous_upgrades = PlayerManager.upgrades.duplicate()
	_previous_states = PlayerManager.states.duplicate()
	_previous_scene_id = LevelManager.scene_id

	PlayerManager.checkpoint = null
	PlayerManager.triggered_events.clear()
	PlayerManager.enemy_groups_defeated.clear()
	PlayerManager.states.clear()
	LevelManager.scene_id = "level_furnace_01"


func after_each() -> void:
	PlayerManager.checkpoint = _previous_checkpoint
	PlayerManager.triggered_events = _previous_triggered_events
	PlayerManager.enemy_groups_defeated = _previous_enemy_groups_defeated
	PlayerManager.upgrades = _previous_upgrades
	PlayerManager.states = _previous_states
	LevelManager.scene_id = _previous_scene_id


func _make_player(_health: float = 125.0) -> Player:
	player = partial_double(PlayerScript).new()
	stub(player, "_ready").to_do_nothing()

	player_health = HealthComponent.new()
	player_health.max_health = _health
	player_health.initial_health = _health
	player.add_child(player_health)
	player.health = player_health

	add_child_autoqfree(player)
	player.add_to_group(&"player")

	return player


func _make_checkpoint(
		_checkpoint_name: String = "checkpoint_01",
		_receivers: Array[String] = ["checkpoint_01"]
) -> Checkpoint:
	pivot = Marker3D.new()
	pivot.position = Vector3(3.0, 0.0, -7.0)
	pivot.rotation.y = PI

	checkpoint = Checkpoint.new()
	checkpoint.name = "Checkpoint"
	checkpoint.checkpoint_name = _checkpoint_name
	checkpoint.receivers_array = _receivers
	checkpoint.add_child(pivot)
	checkpoint.pivot = pivot
	add_child_autoqfree(checkpoint)

	return checkpoint


func test_a_checkpoint_starts_without_a_reached_state() -> void:
	_make_checkpoint()
	_make_player()
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_emitted(PlayerManager, "checkpoint_reached")


func test_activate_emits_the_checkpoint_itself() -> void:
	_make_checkpoint()
	_make_player()
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_emitted_with_parameters(PlayerManager, "checkpoint_reached", [checkpoint])


func test_activate_is_ignored_when_the_same_checkpoint_is_already_current() -> void:
	_make_checkpoint("checkpoint_01", ["checkpoint_01"])
	_make_player()
	PlayerManager.checkpoint = CheckpointData.new(
		100.0,
		Vector3.ZERO,
		Vector3.ZERO,
		"level_furnace_01",
		"checkpoint_01"
	)
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_not_emitted(PlayerManager, "checkpoint_reached")


func test_activate_fires_again_for_a_different_checkpoint() -> void:
	_make_checkpoint("checkpoint_02", ["checkpoint_02"])
	_make_player()
	PlayerManager.checkpoint = CheckpointData.new(
		100.0,
		Vector3.ZERO,
		Vector3.ZERO,
		"level_furnace_01",
		"checkpoint_01"
	)
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_emitted(PlayerManager, "checkpoint_reached")


func test_activate_stores_the_reached_checkpoint_on_the_player_manager() -> void:
	_make_checkpoint("checkpoint_07", ["checkpoint_07"])
	_make_player()
	checkpoint._activate()
	assert_not_null(PlayerManager.checkpoint)
	assert_eq(PlayerManager.checkpoint.checkpoint_name, "checkpoint_07")
	assert_eq(PlayerManager.checkpoint.scene_id, "level_furnace_01")


func test_activate_records_the_checkpoint_name_as_a_triggered_event() -> void:
	_make_checkpoint("checkpoint_08", ["checkpoint_08"])
	_make_player()
	checkpoint._activate()
	assert_true(PlayerManager.triggered_events.has("checkpoint_08"))


func test_activate_is_ignored_when_a_receiver_was_already_triggered() -> void:
	_make_checkpoint("checkpoint_02", ["lever_a"])
	_make_player()
	PlayerManager.triggered_events = ["lever_a"]
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_not_emitted(PlayerManager, "checkpoint_reached")


func test_activate_is_ignored_when_any_receiver_was_already_triggered() -> void:
	_make_checkpoint("checkpoint_02", ["lever_a", "lever_b"])
	_make_player()
	PlayerManager.triggered_events = ["lever_b"]
	watch_signals(PlayerManager)
	checkpoint._activate()
	assert_signal_not_emitted(PlayerManager, "checkpoint_reached")


func test_apply_properties_fills_the_receivers_array() -> void:
	checkpoint = Checkpoint.new()
	add_child_autoqfree(checkpoint)
	checkpoint._func_godot_apply_properties({"receivers": "lever_a lever_b"})
	assert_eq_deep(checkpoint.receivers_array, ["lever_a", "lever_b"] as Array[String])


func test_apply_properties_without_a_receivers_key_leaves_the_array_empty() -> void:
	checkpoint = Checkpoint.new()
	add_child_autoqfree(checkpoint)
	checkpoint._func_godot_apply_properties({})
	assert_eq_deep(checkpoint.receivers_array, [] as Array[String])


func test_apply_properties_replaces_previously_known_receivers() -> void:
	checkpoint = Checkpoint.new()
	checkpoint.receivers_array = ["old_one"]
	add_child_autoqfree(checkpoint)
	checkpoint._func_godot_apply_properties({"receivers": "new_one"})
	assert_eq_deep(checkpoint.receivers_array, ["new_one"] as Array[String])


func test_instance_to_dict_uses_the_pivot_transform() -> void:
	_make_checkpoint("checkpoint_pivot")
	_make_player()
	var data: Dictionary = checkpoint.instance_to_dict()
	assert_eq(data.get("checkpoint_name"), "checkpoint_pivot")
	assert_almost_eq((data.get("position") as Vector3).x, 3.0, 0.001)
	assert_almost_eq((data.get("position") as Vector3).z, -7.0, 0.001)


func test_instance_to_dict_records_the_scene_id() -> void:
	_make_checkpoint()
	_make_player()
	var data: Dictionary = checkpoint.instance_to_dict()
	assert_eq(data.get("scene_id"), "level_furnace_01")


func test_instance_to_dict_records_the_player_health() -> void:
	_make_checkpoint()
	_make_player(90.0)
	player_health.current_health = 42.0
	var data: Dictionary = checkpoint.instance_to_dict()
	assert_almost_eq(float(data.get("health")), 42.0, 0.001)


func test_instance_to_dict_snapshots_the_player_manager_progress() -> void:
	_make_checkpoint()
	_make_player()
	PlayerManager.enemy_groups_defeated = ["group_a"]
	PlayerManager.triggered_events = ["lever_a"]
	PlayerManager.states = {"lever_a": {"used": true}}

	var data: Dictionary = checkpoint.instance_to_dict()

	assert_eq_deep(data.get("enemy_groups_defeated"), ["group_a"])
	assert_eq_deep(data.get("triggered_events"), ["lever_a"])
	assert_eq_deep(data.get("states"), {"lever_a": {"used": true}})


func test_instance_to_dict_snapshot_is_a_copy_of_the_player_manager_state() -> void:
	_make_checkpoint()
	_make_player()
	PlayerManager.enemy_groups_defeated = ["group_a"]

	var data: Dictionary = checkpoint.instance_to_dict()
	PlayerManager.enemy_groups_defeated.append("group_b")

	assert_eq_deep(data.get("enemy_groups_defeated"), ["group_a"])


func test_instance_to_dict_result_can_be_loaded_into_a_checkpoint_data() -> void:
	_make_checkpoint("checkpoint_saved", ["lever_a"])
	_make_player()
	PlayerManager.triggered_events = ["lever_a"]

	var restored: CheckpointData = CheckpointData.from_dict(checkpoint.instance_to_dict())

	assert_eq(restored.checkpoint_name, "checkpoint_saved")
	assert_eq(restored.scene_id, "level_furnace_01")
	assert_almost_eq(restored.health, 125.0, 0.001)
	assert_eq_deep(restored.triggered_events, ["lever_a"])