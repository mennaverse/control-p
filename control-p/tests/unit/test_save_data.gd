extends GutTest

const SLOT: String = "gut_save_data_slot"
const OTHER_SLOT: String = "gut_save_data_other_slot"

var _previous_checkpoint: CheckpointData


func before_each() -> void:
	_previous_checkpoint = PlayerManager.checkpoint
	_cleanup_slots()


func after_each() -> void:
	PlayerManager.checkpoint = _previous_checkpoint
	_cleanup_slots()


func _save_path(_slot: String) -> String:
	return "user://save_%s.save" % _slot


func _cleanup_slots() -> void:
	for slot: String in [SLOT, OTHER_SLOT]:
		var path: String = _save_path(slot)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _make_save_data(_slot: String = SLOT) -> SaveData:
	var save_data: SaveData = SaveData.new(_slot, 1234567890)
	save_data.scene_id = "level_furnace_01"
	save_data.upgrades = [&"parry", &"double_jump"]
	save_data.checkpoint = CheckpointData.new(
		73.5,
		Vector3(1.0, 2.0, 3.0),
		Vector3.ZERO,
		"level_furnace_01",
		"checkpoint_02"
	)
	save_data.checkpoint.upgrades = [&"parry"]
	save_data.checkpoint.enemy_groups_defeated = ["group_a"]
	return save_data


func test_new_save_data_has_empty_defaults() -> void:
	var save_data: SaveData = SaveData.new()
	assert_eq(save_data.slot, "")
	assert_eq(save_data.timestamp, 0)
	assert_eq(save_data.scene_id, "")
	assert_null(save_data.checkpoint)
	assert_eq_deep(save_data.upgrades, [] as Array[String])


func test_save_writes_a_file_to_the_slot() -> void:
	_make_save_data().save()
	assert_true(FileAccess.file_exists(_save_path(SLOT)))


func test_load_returns_null_for_a_slot_that_was_never_saved() -> void:
	assert_null(SaveData.load(SLOT))


func test_save_and_load_roundtrip_keeps_every_field() -> void:
	_make_save_data().save()

	var loaded: SaveData = SaveData.load(SLOT)

	assert_not_null(loaded)
	assert_eq(loaded.slot, SLOT)
	assert_eq(loaded.timestamp, 1234567890)
	assert_eq(loaded.scene_id, "level_furnace_01")
	assert_eq_deep(loaded.upgrades, [&"parry", &"double_jump"] as Array[String])


func test_save_and_load_roundtrip_keeps_the_checkpoint() -> void:
	_make_save_data().save()

	var loaded: SaveData = SaveData.load(SLOT)
	var checkpoint: CheckpointData = loaded.checkpoint

	assert_not_null(checkpoint)
	assert_eq(checkpoint.health, 73.5)
	assert_eq(checkpoint.position, Vector3(1.0, 2.0, 3.0))
	assert_eq(checkpoint.scene_id, "level_furnace_01")
	assert_eq(checkpoint.checkpoint_name, "checkpoint_02")
	assert_eq_deep(checkpoint.upgrades, [&"parry"])
	assert_eq_deep(checkpoint.enemy_groups_defeated, ["group_a"])


func test_saving_again_overwrites_the_previous_save() -> void:
	_make_save_data().save()

	var replacement: SaveData = SaveData.new(SLOT, 999)
	replacement.scene_id = "level_other"
	replacement.save()

	var loaded: SaveData = SaveData.load(SLOT)

	assert_eq(loaded.timestamp, 999)
	assert_eq(loaded.scene_id, "level_other")
	assert_null(loaded.checkpoint)


func test_each_slot_is_stored_independently() -> void:
	_make_save_data().save()

	var other: SaveData = SaveData.new(OTHER_SLOT, 42)
	other.scene_id = "level_other"
	other.save()

	assert_eq(SaveData.load(SLOT).scene_id, "level_furnace_01")
	assert_eq(SaveData.load(OTHER_SLOT).scene_id, "level_other")


func test_save_game_captures_the_scene_id_and_current_checkpoint() -> void:
	PlayerManager.checkpoint = CheckpointData.new(
		50.0,
		Vector3(9.0, 0.0, 9.0),
		Vector3.ZERO,
		"level_furnace_01",
		"checkpoint_05"
	)

	var saved: SaveData = SaveManager.save_game(SLOT, "level_furnace_01")

	assert_eq(saved.scene_id, "level_furnace_01")
	assert_eq(saved.slot, SLOT)
	assert_gt(saved.timestamp, 0)
	assert_eq(saved.checkpoint.checkpoint_name, "checkpoint_05")
	assert_eq(saved.checkpoint.health, 50.0)


func test_save_game_persists_the_same_data_returned_by_load_game() -> void:
	PlayerManager.checkpoint = CheckpointData.new(
		12.0,
		Vector3.ZERO,
		Vector3.ZERO,
		"level_furnace_01",
		"checkpoint_09"
	)

	SaveManager.save_game(SLOT, "level_furnace_01")
	var loaded: SaveData = SaveManager.load_game(SLOT)

	assert_not_null(loaded)
	assert_eq(loaded.scene_id, "level_furnace_01")
	assert_eq(loaded.checkpoint.checkpoint_name, "checkpoint_09")
	assert_eq(loaded.checkpoint.health, 12.0)


func test_load_game_returns_null_for_an_unknown_slot() -> void:
	assert_null(SaveManager.load_game(SLOT))


func test_checkpoint_data_init_stores_every_argument() -> void:
	var checkpoint: CheckpointData = CheckpointData.new(
		80.0,
		Vector3(4.0, 5.0, 6.0),
		Vector3(0.0, 90.0, 0.0),
		"level_x",
		"checkpoint_x"
	)

	assert_eq(checkpoint.health, 80.0)
	assert_eq(checkpoint.position, Vector3(4.0, 5.0, 6.0))
	assert_eq(checkpoint.rotation, Vector3(0.0, 90.0, 0.0))
	assert_eq(checkpoint.scene_id, "level_x")
	assert_eq(checkpoint.checkpoint_name, "checkpoint_x")


func test_checkpoint_data_from_dict_falls_back_to_defaults() -> void:
	var checkpoint: CheckpointData = CheckpointData.from_dict({})

	assert_eq(checkpoint.health, 100.0)
	assert_eq(checkpoint.position, Vector3.ZERO)
	assert_eq(checkpoint.rotation, Vector3.ZERO)
	assert_eq(checkpoint.scene_id, "")
	assert_eq(checkpoint.checkpoint_name, "")
	assert_eq_deep(checkpoint.bullet_types_ammo, {})
	assert_eq_deep(checkpoint.keys_collected, [])
	assert_eq_deep(checkpoint.upgrades, [])
	assert_eq_deep(checkpoint.enemy_groups_defeated, [])
	assert_eq_deep(checkpoint.triggered_events, [])
	assert_eq_deep(checkpoint.states, {})


func test_checkpoint_data_from_dict_reads_every_field() -> void:
	var checkpoint: CheckpointData = CheckpointData.from_dict({
		"health": 33.0,
		"position": Vector3(1.0, 2.0, 3.0),
		"rotation": Vector3(10.0, 20.0, 30.0),
		"scene_id": "level_y",
		"checkpoint_name": "checkpoint_y",
		"bullet_types_ammo": {&"normal": 12},
		"keys_collected": ["key_gold"],
		"upgrades": [&"parry"],
		"enemy_groups_defeated": ["group_a", "group_b"],
		"triggered_events": ["door_gold"],
		"states": {"lever": {"used": true}},
	})

	assert_eq(checkpoint.health, 33.0)
	assert_eq(checkpoint.position, Vector3(1.0, 2.0, 3.0))
	assert_eq(checkpoint.rotation, Vector3(10.0, 20.0, 30.0))
	assert_eq(checkpoint.scene_id, "level_y")
	assert_eq(checkpoint.checkpoint_name, "checkpoint_y")
	assert_eq_deep(checkpoint.bullet_types_ammo, {&"normal": 12})
	assert_eq_deep(checkpoint.keys_collected, ["key_gold"])
	assert_eq_deep(checkpoint.upgrades, [&"parry"])
	assert_eq_deep(checkpoint.enemy_groups_defeated, ["group_a", "group_b"])
	assert_eq_deep(checkpoint.triggered_events, ["door_gold"])
	assert_eq_deep(checkpoint.states, {"lever": {"used": true}})


func test_checkpoint_data_reset_restores_the_vitals() -> void:
	var checkpoint: CheckpointData = CheckpointData.new(
		10.0,
		Vector3(1.0, 1.0, 1.0),
		Vector3(0.0, 45.0, 0.0),
		"level_z",
		"checkpoint_z"
	)
	checkpoint.upgrades = [&"parry"]
	checkpoint.triggered_events = ["door_gold"]
	checkpoint.states = {"lever": {"used": true}}

	checkpoint.reset()

	assert_eq(checkpoint.health, 100.0)
	assert_eq(checkpoint.position, Vector3.ZERO)
	assert_eq(checkpoint.rotation, Vector3.ZERO)
	assert_eq_deep(checkpoint.upgrades, [])
	assert_eq_deep(checkpoint.triggered_events, [])
	assert_eq_deep(checkpoint.states, {})


func test_checkpoint_data_reset_keeps_the_identity_of_the_checkpoint() -> void:
	var checkpoint: CheckpointData = CheckpointData.new(
		10.0,
		Vector3(1.0, 1.0, 1.0),
		Vector3.ZERO,
		"level_z",
		"checkpoint_z"
	)

	checkpoint.reset()

	assert_eq(checkpoint.scene_id, "level_z")
	assert_eq(checkpoint.checkpoint_name, "checkpoint_z")


func test_checkpoint_data_reset_clears_bullet_ammo() -> void:
	var checkpoint: CheckpointData = CheckpointData.new(10.0, Vector3.ZERO, Vector3.ZERO)
	checkpoint.bullet_types_ammo = {&"normal": 5}

	checkpoint.reset()

	assert_eq_deep(checkpoint.bullet_types_ammo, {})


func test_checkpoint_data_to_dict_roundtrips_through_from_dict() -> void:
	var original: CheckpointData = CheckpointData.new(
		64.0,
		Vector3(7.0, 8.0, 9.0),
		Vector3(1.0, 2.0, 3.0),
		"level_roundtrip",
		"checkpoint_roundtrip"
	)
	original.bullet_types_ammo = {&"normal": 7, &"heavy": 2}
	original.keys_collected = ["key_gold"]
	original.upgrades = [&"parry"]
	original.enemy_groups_defeated = ["group_a"]
	original.triggered_events = ["door_gold"]
	original.states = {"lever_1": {"used": true}}

	var restored: CheckpointData = CheckpointData.from_dict(original.to_dict())

	assert_eq(restored.health, 64.0)
	assert_eq(restored.position, Vector3(7.0, 8.0, 9.0))
	assert_eq(restored.rotation, Vector3(1.0, 2.0, 3.0))
	assert_eq(restored.scene_id, "level_roundtrip")
	assert_eq(restored.checkpoint_name, "checkpoint_roundtrip")
	assert_eq_deep(restored.bullet_types_ammo, {&"normal": 7, &"heavy": 2})
	assert_eq_deep(restored.keys_collected, ["key_gold"])
	assert_eq_deep(restored.upgrades, [&"parry"])
	assert_eq_deep(restored.enemy_groups_defeated, ["group_a"])
	assert_eq_deep(restored.triggered_events, ["door_gold"])
	assert_eq_deep(restored.states, {"lever_1": {"used": true}})


func test_checkpoint_data_to_dict_copies_the_collections() -> void:
	var checkpoint: CheckpointData = CheckpointData.new(10.0, Vector3.ZERO, Vector3.ZERO)
	checkpoint.triggered_events = ["door_gold"]
	checkpoint.states = {"lever_1": {"used": true}}

	var data: Dictionary = checkpoint.to_dict()
	data["triggered_events"].append("door_emerald")
	data["states"]["lever_1"]["used"] = false

	assert_eq_deep(checkpoint.triggered_events, ["door_gold"])
	assert_eq_deep(checkpoint.states, {"lever_1": {"used": true}})


func test_save_data_to_dict_roundtrips_through_from_dict() -> void:
	var original: SaveData = _make_save_data()

	var restored: SaveData = SaveData.from_dict(original.to_dict())

	assert_eq(restored.slot, SLOT)
	assert_eq(restored.timestamp, 1234567890)
	assert_eq(restored.scene_id, "level_furnace_01")
	assert_eq_deep(restored.upgrades, [&"parry", &"double_jump"] as Array[String])
	assert_eq(restored.checkpoint.checkpoint_name, "checkpoint_02")
	assert_eq(restored.checkpoint.health, 73.5)


func test_save_data_from_dict_without_checkpoint_keeps_it_null() -> void:
	var restored: SaveData = SaveData.from_dict({"slot": "s", "timestamp": 3})

	assert_null(restored.checkpoint)
	assert_eq(restored.scene_id, "")
	assert_eq_deep(restored.upgrades, [] as Array[String])


func test_load_returns_null_when_the_file_does_not_hold_a_dictionary() -> void:
	var path: String = _save_path(SLOT)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_var("not a save")
	file.close()

	assert_null(SaveData.load(SLOT))