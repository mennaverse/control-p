extends GutTest

const BulletManagerScript: GDScript = preload("res://autoloads/bullet_manager/bullet_manager.gd")

var manager: Node
var normal: BulletType
var flame: BulletType


func before_each() -> void:
	normal = BulletType.new()
	normal.remaining_ammo = 10
	normal.max_ammo_amount = 50
	flame = BulletType.new()
	flame.remaining_ammo = 25
	flame.max_ammo_amount = 100
	manager = BulletManagerScript.new()
	manager.types.append_array([normal, flame])


func after_each() -> void:
	if manager and not manager.is_inside_tree():
		manager.free()


func test_has_bullet_type_false_when_missing() -> void:
	assert_false(manager.has_bullet_type(BulletType.new()))


func test_has_bullet_type_false_when_no_matching_upgrade() -> void:
	normal.available = true
	assert_false(manager.has_bullet_type(normal))


func test_has_bullet_type_true_when_matching_upgrade() -> void:
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.bullet_type = normal
	PlayerManager.upgrades.append(upgrade)
	assert_true(manager.has_bullet_type(normal))
	PlayerManager.upgrades.erase(upgrade)


func test_get_bullet_count_returns_remaining() -> void:
	assert_eq(manager.get_bullet_count(normal), 10)
	assert_eq(manager.get_bullet_count(flame), 25)


func test_get_bullet_count_returns_zero_for_missing() -> void:
	assert_eq(manager.get_bullet_count(BulletType.new()), 0)


func test_can_pickup_ammo_false_when_full() -> void:
	normal.remaining_ammo = 50
	normal.max_ammo_amount = 50
	assert_false(manager.can_pickup_ammo(normal))


func test_can_pickup_ammo_true_when_lower() -> void:
	assert_true(manager.can_pickup_ammo(normal))


func test_can_pickup_ammo_false_for_missing_type() -> void:
	assert_false(manager.can_pickup_ammo(BulletType.new()))