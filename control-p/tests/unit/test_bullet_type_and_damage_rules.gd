extends GutTest


class SpyStatusEffectComponent extends StatusEffectComponent:
	var applied: Array[StatusEffect] = []

	func apply(effect: StatusEffect) -> void:
		applied.append(effect)


func test_bullet_type_defaults() -> void:
	var bt: BulletType = BulletType.new()
	assert_eq(bt.type, &"normal")
	assert_eq(bt.damage_base, 7.0)
	assert_eq(bt.max_ammo_amount, 50)
	assert_eq(bt.default_ammo_amount, 50)
	assert_false(bt.available)
	assert_false(bt.infinite_ammo)
	assert_eq(bt.remaining_ammo, 0)


func test_bullet_damage_rule_calculates_damage() -> void:
	var rule: BulletDamageRule = BulletDamageRule.new()
	var bt: BulletType = BulletType.new()
	bt.damage_base = 10.0
	rule.bullet_type = bt
	rule.multiplier = 2.0
	assert_eq(rule.calculate_damage(), 20.0)


func test_bullet_damage_rule_default_multiplier() -> void:
	var rule: BulletDamageRule = BulletDamageRule.new()
	var bt: BulletType = BulletType.new()
	bt.damage_base = 5.0
	rule.bullet_type = bt
	assert_eq(rule.calculate_damage(), 5.0)


func test_enemy_bullet_damage_rule_defaults() -> void:
	var rule: EnemyBulletDamageRule = EnemyBulletDamageRule.new()
	assert_eq(rule.damage, 10.0)
	assert_eq(rule.multiplier, 1.0)


func test_enemy_type_defaults() -> void:
	var enemy_type: EnemyType = EnemyType.new()
	assert_eq(enemy_type.health, 25.0)
	assert_eq(enemy_type.gravity, 10.0)
	assert_eq(enemy_type.detection_radius, 200.0)
	assert_eq(enemy_type.initial_state, &"idle")


func test_enemy_bullet_type_defaults() -> void:
	var enemy_bullet_type: EnemyBulletType = EnemyBulletType.new()
	assert_eq(enemy_bullet_type.name, &"parryable")
	assert_eq(enemy_bullet_type.damage, 8.0)
	assert_eq(enemy_bullet_type.speed, 15.0)
	assert_eq(enemy_bullet_type.lifetime, 5.0)
	assert_true(enemy_bullet_type.reflectable)
