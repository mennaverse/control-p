extends GutTest

const PlayerManagerScript: GDScript = preload("res://autoloads/player_manager/player_manager.gd")

var manager: Node
var upgrade_one: Upgrade
var upgrade_two: Upgrade


func before_each() -> void:
	manager = PlayerManagerScript.new()
	upgrade_one = _make_upgrade(&"test_one")
	upgrade_two = _make_upgrade(&"test_two")
	manager.existing_upgrades.append(upgrade_one)
	manager.existing_upgrades.append(upgrade_two)
	manager.upgrades.clear()


func after_each() -> void:
	if is_instance_valid(manager):
		manager.free()


func _make_upgrade(_name: StringName) -> Upgrade:
	var upgrade: Upgrade = load("res://resources/scripts/upgrades/parry_upgrade.gd").new()
	upgrade.name = _name
	return upgrade


func _make_bullet_upgrade(_name: StringName, _bullet_type: BulletType) -> BulletUpgrade:
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.name = _name
	upgrade.bullet_type = _bullet_type
	manager.existing_upgrades.append(upgrade)
	return upgrade


func _make_bullet_type(_type: StringName) -> BulletType:
	var bullet_type: BulletType = BulletType.new()
	bullet_type.type = _type
	bullet_type.available = true
	return bullet_type


func test_has_upgrade_false_when_locked() -> void:
	assert_false(manager.has_upgrade(upgrade_one))


func test_unlock_upgrade_marks_and_emits() -> void:
	watch_signals(manager)
	manager.unlock_upgrade(upgrade_one)
	assert_true(manager.has_upgrade(upgrade_one))
	assert_signal_emitted(manager, "upgraded")
	assert_signal_emitted_with_parameters(manager, "upgraded", [upgrade_one])


func test_unlock_upgrade_ignores_unknown_upgrade() -> void:
	watch_signals(manager)
	var unknown: Upgrade = _make_upgrade(&"unknown")
	manager.unlock_upgrade(unknown)
	assert_signal_not_emitted(manager, "upgraded")


func test_lock_upgrade_relocks() -> void:
	manager.unlock_upgrade(upgrade_one)
	manager.lock_upgrade(upgrade_one)
	assert_false(manager.has_upgrade(upgrade_one))


func test_unlock_upgrade_only_emits_once() -> void:
	watch_signals(manager)
	manager.unlock_upgrade(upgrade_one)
	manager.unlock_upgrade(upgrade_one)
	assert_signal_emit_count(manager, "upgraded", 1)
	assert_eq(manager.upgrades.size(), 1)


func test_unlock_upgrade_keeps_the_unlock_order() -> void:
	manager.unlock_upgrade(upgrade_one)
	manager.unlock_upgrade(upgrade_two)
	assert_eq_deep(manager.upgrades, [upgrade_one, upgrade_two])


func test_lock_upgrade_of_a_locked_upgrade_is_a_no_op() -> void:
	manager.lock_upgrade(upgrade_one)
	assert_eq(manager.upgrades.size(), 0)


func test_reset_run_gives_the_default_upgrades() -> void:
	manager.default_upgrades.assign([upgrade_one])
	manager.upgrades.assign([upgrade_two])

	manager.reset_run()

	assert_eq_deep(manager.upgrades, [upgrade_one])


func test_reset_run_does_not_duplicate_a_default_upgrade() -> void:
	manager.default_upgrades.assign([upgrade_one])
	manager.upgrades.assign([upgrade_one])

	manager.reset_run()

	assert_eq(manager.upgrades.size(), 1)


func test_reset_run_clears_the_run_progress() -> void:
	manager.default_upgrades.clear()
	manager.checkpoint = CheckpointData.new(50.0, Vector3.ONE, Vector3.ZERO, "level_x", "cp_x")
	manager.current_bullet_type = _make_bullet_type(&"normal")
	manager.current_bullet_type_index = 3
	manager.enemy_groups_defeated = ["group_a"]
	manager.triggered_events = ["lever_a"]
	manager.states = {"lever_a": {"used": true}}

	manager.reset_run()

	assert_null(manager.checkpoint)
	assert_null(manager.current_bullet_type)
	assert_eq(manager.current_bullet_type_index, 0)
	assert_eq_deep(manager.enemy_groups_defeated, [])
	assert_eq_deep(manager.triggered_events, [])
	assert_eq_deep(manager.states, {})


func test_get_entity_state_of_an_unknown_entity_is_empty() -> void:
	assert_eq_deep(manager.get_entity_state(&"unknown"), {})


func test_set_entity_state_stores_a_dictionary() -> void:
	manager.set_entity_state(&"lever_a", {"used": true})
	assert_eq_deep(manager.get_entity_state(&"lever_a"), {"used": true})


func test_set_entity_state_overwrites_a_previous_value() -> void:
	manager.set_entity_state(&"lever_a", {"used": true})
	manager.set_entity_state(&"lever_a", {"used": false})
	assert_eq_deep(manager.get_entity_state(&"lever_a"), {"used": false})


func test_set_entity_state_copies_the_given_dictionary() -> void:
	var value: Dictionary = {"used": true}
	manager.set_entity_state(&"lever_a", value)
	value["used"] = false
	assert_eq_deep(manager.get_entity_state(&"lever_a"), {"used": true})


func test_has_entity_state_reflects_stored_entities() -> void:
	assert_false(manager.has_entity_state(&"lever_a"))
	manager.set_entity_state(&"lever_a", {"used": true})
	assert_true(manager.has_entity_state(&"lever_a"))


func test_has_entity_state_accepts_a_string_name() -> void:
	manager.set_entity_state(&"lever_a", {"used": true})
	assert_true(manager.has_entity_state("lever_a"))


func test_has_bullet_upgrade_without_a_matching_upgrade() -> void:
	var bullet_type: BulletType = _make_bullet_type(&"normal")
	assert_false(manager.has_bullet_upgrade(bullet_type))


func test_has_bullet_upgrade_with_a_matching_upgrade() -> void:
	var bullet_type: BulletType = _make_bullet_type(&"normal")
	manager.unlock_upgrade(_make_bullet_upgrade(&"bullet_normal", bullet_type))
	assert_true(manager.has_bullet_upgrade(bullet_type))


func test_get_bullet_types_only_collects_bullet_upgrades() -> void:
	var normal: BulletType = _make_bullet_type(&"normal")
	var heavy: BulletType = _make_bullet_type(&"heavy")
	manager.unlock_upgrade(_make_bullet_upgrade(&"bullet_normal", normal))
	manager.unlock_upgrade(upgrade_one)
	manager.unlock_upgrade(_make_bullet_upgrade(&"bullet_heavy", heavy))

	assert_eq_deep(manager.get_bullet_types(), [normal, heavy])


func test_get_bullet_types_is_empty_without_bullet_upgrades() -> void:
	manager.unlock_upgrade(upgrade_one)
	assert_eq_deep(manager.get_bullet_types(), [] as Array[BulletType])


func test_find_bullet_upgrade_returns_the_matching_upgrade() -> void:
	var normal: BulletType = _make_bullet_type(&"normal")
	var upgrade: BulletUpgrade = _make_bullet_upgrade(&"bullet_normal", normal)
	manager.unlock_upgrade(upgrade)
	assert_eq(manager.find_bullet_upgrade(normal), upgrade)


func test_find_bullet_upgrade_returns_null_when_missing() -> void:
	assert_null(manager.find_bullet_upgrade(_make_bullet_type(&"normal")))


func test_find_bullet_upgrade_index_points_at_the_upgrade_position() -> void:
	var normal: BulletType = _make_bullet_type(&"normal")
	manager.unlock_upgrade(upgrade_one)
	manager.unlock_upgrade(_make_bullet_upgrade(&"bullet_normal", normal))
	assert_eq(manager.find_bullet_upgrade_index(normal), 1)


func test_find_bullet_upgrade_index_is_minus_one_when_missing() -> void:
	var normal: BulletType = _make_bullet_type(&"normal")
	manager.unlock_upgrade(upgrade_one)
	assert_eq(manager.find_bullet_upgrade_index(normal), -1)


func test_default_values() -> void:
	assert_eq(manager.mouse_sensitivity, 0.5)
	assert_eq(manager.analog_sensitivity, 150.0)
	assert_true(manager.can_move)
