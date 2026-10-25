extends GutTest

const BulletScene: PackedScene = preload("res://entities/bullet/bullet.tscn")


class SpyPool extends BulletPool:
	var released: Array[Node3D] = []

	func _init() -> void:
		pass

	func release_bullet(bullet: Node3D) -> void:
		released.append(bullet)


class ShotNode extends Node3D:
	var shot_calls: int = 0

	func shot(_bullet: Bullet) -> void:
		shot_calls += 1


class ShotArea extends Area3D:
	var shot_calls: int = 0

	func shot(_bullet: Bullet) -> void:
		shot_calls += 1


class BodyWithChildArea extends CharacterBody3D:
	var shot_calls: int = 0
	var child_area: Area3D

	func shot(_bullet: Bullet) -> void:
		shot_calls += 1

	func _init() -> void:
		child_area = Area3D.new()
		add_child(child_area)


class BouncingShotParent extends Node3D:
	var area: Area3D

	func _init() -> void:
		area = Area3D.new()
		add_child(area)

	func shot(bullet: Bullet) -> bool:
		bullet.bounce()
		return false


func _spawn_bullet() -> Bullet:
	var bullet: Bullet = BulletScene.instantiate()
	add_child_autoqfree(bullet)
	return bullet


func _first_type() -> BulletType:
	return BulletManager.types[0]


func test_starts_hidden_with_collision_disabled() -> void:
	var bullet: Bullet = _spawn_bullet()
	assert_false(bullet.visible)
	assert_true(bullet.collision.disabled)


func test_fire_sets_velocity_and_shows_bullet() -> void:
	var bullet: Bullet = _spawn_bullet()
	var bt: BulletType = _first_type()
	bullet.fire(Vector3(0, 0, -1), bt)
	assert_eq(bullet.velocity, Vector3(0, 0, -1) * bullet.speed)
	assert_true(bullet.visible)
	assert_false(bullet.collision.disabled)
	assert_eq(bullet.current_type, bt)
	assert_true(bullet.lifetime_timer.time_left > 0.0)


func test_bounce_inverts_velocity() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet.bounce()
	assert_eq(bullet.velocity, Vector3(-1, 0, 0) * bullet.speed)


func test_disappear_hides_and_releases_to_pool() -> void:
	var bullet: Bullet = _spawn_bullet()
	var pool: SpyPool = SpyPool.new()
	bullet.set_meta(&"bullet_pool", pool)
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet._disappear()
	assert_false(bullet.visible)
	assert_eq(pool.released.size(), 1)
	assert_eq(pool.released[0], bullet)


func test_disappear_without_pool_meta_does_not_crash() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet._disappear()
	assert_false(bullet.visible)


func test_timeout_disappears_bullet() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	assert_true(bullet.visible)
	bullet._on_timeout()
	assert_false(bullet.visible)


func test_body_entered_disappears_and_calls_shot() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: ShotNode = ShotNode.new()
	add_child_autoqfree(target)
	bullet._on_body_entered(target)
	assert_false(bullet.visible)
	assert_eq(target.shot_calls, 1)


func test_area_entered_disappears_and_calls_shot() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: ShotArea = ShotArea.new()
	add_child_autoqfree(target)
	bullet._on_area_entered(target)
	assert_false(bullet.visible)
	assert_eq(target.shot_calls, 1)


func test_area_parent_can_bounce_bullet_without_consuming_it() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: BouncingShotParent = BouncingShotParent.new()
	add_child_autoqfree(target)
	bullet._on_area_entered(target.area)
	assert_true(bullet.visible)
	assert_false(bullet.consumed)
	assert_eq(bullet.velocity, Vector3(-1, 0, 0) * bullet.speed)


func test_body_entered_without_shot_method_just_disappears() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var plain: Node3D = Node3D.new()
	add_child_autoqfree(plain)
	bullet._on_body_entered(plain)
	assert_false(bullet.visible)


func test_body_and_its_child_area_only_damage_once() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: BodyWithChildArea = BodyWithChildArea.new()
	add_child_autoqfree(target)
	bullet._on_body_entered(target)
	bullet._on_area_entered(target.child_area)
	assert_eq(target.shot_calls, 1)


func test_released_bullet_ignores_further_overlaps() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var first_body: ShotNode = ShotNode.new()
	add_child_autoqfree(first_body)
	var second_body: ShotNode = ShotNode.new()
	add_child_autoqfree(second_body)
	var second_area: ShotArea = ShotArea.new()
	add_child_autoqfree(second_area)
	bullet._on_body_entered(first_body)
	bullet._on_body_entered(second_body)
	bullet._on_area_entered(second_area)
	assert_eq(first_body.shot_calls, 1)
	assert_eq(second_body.shot_calls, 0)
	assert_eq(second_area.shot_calls, 0)


func test_fire_rearms_a_consumed_bullet() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet._disappear()
	assert_true(bullet.consumed)
	bullet.fire(Vector3(1, 0, 0), _first_type())
	assert_false(bullet.consumed)
	var target: ShotNode = ShotNode.new()
	add_child_autoqfree(target)
	bullet._on_body_entered(target)
	assert_eq(target.shot_calls, 1)


func test_visibility_changed_toggles_physics_processing() -> void:
	var bullet: Bullet = _spawn_bullet()
	assert_false(bullet.is_physics_processing())
	bullet.fire(Vector3(1, 0, 0), _first_type())
	assert_true(bullet.is_physics_processing())
	bullet._disappear()
	assert_false(bullet.is_physics_processing())


func test_physics_process_moves_bullet() -> void:
	var bullet: Bullet = _spawn_bullet()
	bullet.fire(Vector3(2, 0, 0), _first_type())
	var start: Vector3 = bullet.global_position
	bullet._physics_process(0.5)
	assert_eq(bullet.global_position, start + Vector3(2, 0, 0) * bullet.speed * 0.5)