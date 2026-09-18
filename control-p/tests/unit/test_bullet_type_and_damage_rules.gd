extends GutTest


class ConcreteBossRule extends BossBulletDamageRule:
	func apply(_target_boss: BossBase, _bullet: Bullet) -> float:
		return 0.0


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


func test_boss_bullet_damage_rule_matches_any_without_filters() -> void:
	var rule: ConcreteBossRule = ConcreteBossRule.new()
	assert_true(rule.matches(null, null))
	assert_true(rule.matches(BossType.new(), BulletType.new()))


func test_boss_bullet_damage_rule_matches_boss_type() -> void:
	var rule: ConcreteBossRule = ConcreteBossRule.new()
	var matching_boss: BossType = BossType.new()
	var other_boss: BossType = BossType.new()
	rule.boss_type = matching_boss
	assert_true(rule.matches(matching_boss, null))
	assert_false(rule.matches(other_boss, null))
	rule.boss_type = null
	assert_true(rule.matches(matching_boss, null))


func test_boss_bullet_damage_rule_matches_bullet_type() -> void:
	var rule: ConcreteBossRule = ConcreteBossRule.new()
	var matching_bullet: BulletType = BulletType.new()
	var other_bullet: BulletType = BulletType.new()
	rule.bullet_type = matching_bullet
	assert_true(rule.matches(null, matching_bullet))
	assert_false(rule.matches(null, other_bullet))


func test_boss_bullet_damage_rule_requires_both_when_both_set() -> void:
	var rule: ConcreteBossRule = ConcreteBossRule.new()
	var boss: BossType = BossType.new()
	var bullet: BulletType = BulletType.new()
	rule.boss_type = boss
	rule.bullet_type = bullet
	assert_true(rule.matches(boss, bullet))
	assert_false(rule.matches(boss, BulletType.new()))
	assert_false(rule.matches(BossType.new(), bullet))


func test_boss_status_effect_damage_rule_applies_effects_and_damage() -> void:
	var boss: BossBase = double(BossBase).new()
	add_child_autoqfree(boss)
	var spy: SpyStatusEffectComponent = SpyStatusEffectComponent.new()
	boss.add_child(spy)
	boss.status_effect = spy
	var rule: BossStatusEffectDamageRule = BossStatusEffectDamageRule.new()
	rule.damage = 5.0
	rule.multiplier = 3.0
	var effect: StatusEffect = StatusEffect.new()
	rule.effects = [effect]
	var damage: float = rule.apply(boss, null)
	assert_eq(damage, 15.0)
	assert_eq(spy.applied.size(), 1)
	assert_eq(spy.applied[0], effect)


func test_boss_status_effect_damage_rule_no_effects() -> void:
	var boss: BossBase = double(BossBase).new()
	add_child_autoqfree(boss)
	var spy: SpyStatusEffectComponent = SpyStatusEffectComponent.new()
	boss.add_child(spy)
	boss.status_effect = spy
	var rule: BossStatusEffectDamageRule = BossStatusEffectDamageRule.new()
	rule.damage = 8.0
	rule.multiplier = 1.0
	var damage: float = rule.apply(boss, null)
	assert_eq(damage, 8.0)
	assert_eq(spy.applied.size(), 0)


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


func test_boss_type_defaults() -> void:
	var boss_type: BossType = BossType.new()
	assert_eq(boss_type.health, 0)