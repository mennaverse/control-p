extends GutTest

const PlayerScript: Script = preload("res://entities/player/player.gd")

var _off_tree_nodes: Array[Node] = []
var _seeded_upgrades: Array[Upgrade] = []


func _make_player() -> Player:
	var player: Player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(player)
	return player


func _seed_bullet_upgrade_for(bullet_type: BulletType) -> BulletUpgrade:
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.bullet_type = bullet_type
	PlayerManager.existing_upgrades.append(upgrade)
	_seeded_upgrades.append(upgrade)
	return upgrade


func after_each() -> void:
	for node: Node in _off_tree_nodes:
		if is_instance_valid(node):
			node.free()
	_off_tree_nodes.clear()
	for upgrade: Upgrade in _seeded_upgrades:
		PlayerManager.existing_upgrades.erase(upgrade)
		PlayerManager.upgrades.erase(upgrade)
	_seeded_upgrades.clear()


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


func test_bullet_upgrade_apply_unlocks_and_remove_relocks() -> void:
	var target_type: BulletType = BulletManager.types[0]
	var upgrade: BulletUpgrade = _seed_bullet_upgrade_for(target_type)
	upgrade._apply(_make_player())
	assert_true(PlayerManager.has_upgrade(upgrade))
	upgrade._remove(_make_player())
	assert_false(PlayerManager.has_upgrade(upgrade))


func test_bullet_upgrade_remove_only_touches_matching_type() -> void:
	var first: BulletType = BulletManager.types[0]
	var second: BulletType = BulletManager.types[1]
	var first_upgrade: BulletUpgrade = _seed_bullet_upgrade_for(first)
	var second_upgrade: BulletUpgrade = _seed_bullet_upgrade_for(second)
	first_upgrade._apply(_make_player())
	second_upgrade._apply(_make_player())
	second_upgrade._remove(_make_player())
	assert_true(PlayerManager.has_upgrade(first_upgrade))
	assert_false(PlayerManager.has_upgrade(second_upgrade))