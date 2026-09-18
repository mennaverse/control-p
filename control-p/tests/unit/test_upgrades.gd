extends GutTest

const PlayerScript: Script = preload("res://entities/player/player.gd")

var _off_tree_nodes: Array[Node] = []


func _make_player() -> Player:
	var player: Player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(player)
	return player


func after_each() -> void:
	for node: Node in _off_tree_nodes:
		if is_instance_valid(node):
			node.free()
	_off_tree_nodes.clear()


func test_parry_upgrade_apply_and_remove_toggle_can_parry() -> void:
	var player: Player = _make_player()
	player.can_parry = false
	var upgrade: ParryUpgrade = ParryUpgrade.new()
	upgrade._apply(player)
	assert_true(player.can_parry)
	upgrade._remove(player)
	assert_false(player.can_parry)


func test_double_jump_upgrade_keeps_extra_jumps_default() -> void:
	var upgrade: DoubleJumpUpgrade = DoubleJumpUpgrade.new()
	assert_eq(upgrade.extra_jumps, 1)


func test_bullet_upgrade_apply_marks_available() -> void:
	var target_type: BulletType = BulletManager.types[0]
	var previous_available: bool = target_type.available
	target_type.available = false
	var player: Player = _make_player()
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.bullet_type = target_type
	upgrade._apply(player)
	assert_true(target_type.available)
	upgrade._remove(player)
	assert_false(target_type.available)
	target_type.available = previous_available


func test_bullet_upgrade_remove_only_touches_matching_type() -> void:
	var first: BulletType = BulletManager.types[0]
	var second: BulletType = BulletManager.types[1]
	var previous_first: bool = first.available
	var previous_second: bool = second.available
	first.available = true
	second.available = true
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.bullet_type = second
	upgrade._remove(_make_player())
	assert_true(first.available)
	assert_false(second.available)
	first.available = previous_first
	second.available = previous_second