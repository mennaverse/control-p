extends GutTest

var health: HealthComponent


func before_each() -> void:
	health = HealthComponent.new()
	add_child_autoqfree(health)


func test_defaults_on_ready() -> void:
	assert_eq(health.max_health, 125.0)
	assert_eq(health.current_health, 125.0)
	assert_true(health.alive)
	assert_false(health.taking_damage)


func test_take_damage_reduces_current_health() -> void:
	health.take_damage(25.0)
	assert_eq(health.current_health, 100.0)


func test_take_damage_clamps_at_zero() -> void:
	health.take_damage(999.0)
	assert_eq(health.current_health, 0.0)


func test_take_damage_emits_health_changed() -> void:
	watch_signals(health)
	health.take_damage(10.0)
	assert_signal_emitted(health, "health_changed")
	assert_signal_emitted(health, "health_changed", 1)


func test_dies_when_health_reaches_zero() -> void:
	watch_signals(health)
	health.take_damage(health.max_health)
	assert_eq(health.current_health, 0.0)
	assert_false(health.alive)
	assert_signal_emitted(health, "died")


func test_heal_restores_health() -> void:
	health.take_damage(50.0)
	health.heal(30.0)
	assert_eq(health.current_health, 105.0)


func test_heal_is_capped_at_max_without_overheal() -> void:
	health.take_damage(10.0)
	health.heal(999.0)
	assert_eq(health.current_health, health.max_health)


func test_heal_with_overheal_goes_above_max() -> void:
	health.heal(10.0, true)
	assert_eq(health.current_health, health.max_health + 10.0)


func test_infinite_life_ignores_damage() -> void:
	health.infinite_life = true
	health.take_damage(50.0)
	assert_eq(health.current_health, health.max_health)


func test_damage_ignored_after_death() -> void:
	health.take_damage(health.max_health)
	health.take_damage(10.0)
	assert_eq(health.current_health, 0.0)


func test_start_slow_damage_deals_immediate_damage_and_timed() -> void:
	health.start_take_damage_slowly(10.0, 0.5)
	assert_eq(health.current_health, health.max_health - 10.0)
	assert_true(health.taking_damage)
	health._process(0.5)
	assert_eq(health.current_health, health.max_health - 20.0)


func test_stop_slow_damage_halts_further_damage() -> void:
	health.start_take_damage_slowly(10.0, 0.5)
	health.stop_take_damage_slowly()
	assert_false(health.taking_damage)
	health._process(1.0)
	assert_eq(health.current_health, health.max_health - 10.0)


func test_slow_damage_ticks_every_cooldown_period() -> void:
	health.start_take_damage_slowly(5.0, 0.7)
	health._process(0.5)
	health._process(0.5)
	assert_eq(health.current_health, health.max_health - 10.0)
	health._process(0.7)
	assert_eq(health.current_health, health.max_health - 15.0)


func test_health_changed_emits_on_heal() -> void:
	watch_signals(health)
	health.take_damage(10.0)
	health.heal(5.0)
	assert_signal_emitted(health, "health_changed", 2)