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


func test_default_values() -> void:
	assert_eq(manager.mouse_sensitivity, 0.5)
	assert_eq(manager.analog_sensitivity, 150.0)
	assert_true(manager.can_move)
