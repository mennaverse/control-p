extends GutTest

const EnemyBulletScene: PackedScene = preload("res://entities/enemy_bullet/enemy_bullet.tscn")


class SpyPool extends BulletPool:
	var released: Array[Node3D] = []

	func _init() -> void:
		pass

	func release_bullet(bullet: Node3D) -> void:
		released.append(bullet)


class ShotNode extends Node3D:
	var enemy_shot_calls: int = 0

	func enemy_shot(_bullet: EnemyBullet) -> void:
		enemy_shot_calls += 1


class ShotArea extends Area3D:
	var enemy_shot_calls: int = 0

	func enemy_shot(_bullet: EnemyBullet) -> void:
		enemy_shot_calls += 1


class ShotAreaParent extends Node3D:
	var enemy_shot_calls: int = 0
	var area: Area3D

	func _init() -> void:
		area = Area3D.new()
		add_child(area)

	func enemy_shot(_bullet: EnemyBullet) -> void:
		enemy_shot_calls += 1


func _spawn_bullet() -> EnemyBullet:
	var bullet: EnemyBullet = EnemyBulletScene.instantiate()
	add_child_autoqfree(bullet)
	return bullet


func _first_type() -> EnemyBulletType:
	return EnemyBulletManager.types[0]


func test_starts_hidden_with_collision_disabled() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	assert_false(bullet.visible)
	assert_true(bullet.collision.disabled)
	assert_false(bullet.is_reflected)


func test_fire_sets_velocity_and_toggles_masks() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	var bt: EnemyBulletType = _first_type()
	bullet.fire(Vector3(0, 1, 0), bt)
	assert_eq(bullet.velocity, Vector3(0, 1, 0) * bt.speed)
	assert_true(bullet.visible)
	assert_false(bullet.collision.disabled)
	assert_false(bullet.is_reflected)
	assert_true(bullet.area.get_collision_layer_value(6))
	assert_false(bullet.area.get_collision_layer_value(3))
	assert_true(bullet.area.get_collision_mask_value(1))
	assert_false(bullet.area.get_collision_mask_value(Consts.ENEMY_MASK))
	assert_true(bullet.area.get_collision_mask_value(Consts.PLAYER_MASK))
	assert_true(bullet.area.get_collision_mask_value(4))
	assert_false(bullet.area.get_collision_mask_value(6))


func test_collide_disables_collision_and_hides() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet.collide()
	assert_true(bullet.collision.disabled)
	assert_false(bullet.visible)
	assert_eq(bullet.velocity, Vector3.ZERO)


func test_reflect_marks_reflected_and_toggles_masks() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	var bt: EnemyBulletType = _first_type()
	bullet.fire(Vector3(0, 1, 0), bt)
	bullet.reflect(Vector3(0, -1, 0.5), null)
	assert_true(bullet.is_reflected)
	assert_eq(bullet.velocity, Vector3(0, -1, 0.5) * bt.speed * 1.5)
	assert_true(bullet.area.get_collision_mask_value(1))
	assert_true(bullet.area.get_collision_mask_value(Consts.ENEMY_MASK))
	assert_false(bullet.area.get_collision_mask_value(Consts.PLAYER_MASK))
	assert_true(bullet.area.get_collision_mask_value(4))
	assert_false(bullet.area.get_collision_mask_value(6))


func test_disappear_hides_and_releases_to_pool() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	var pool: SpyPool = SpyPool.new()
	bullet.set_meta(&"bullet_pool", pool)
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet._disappear()
	assert_false(bullet.visible)
	assert_eq(pool.released.size(), 1)
	assert_eq(pool.released[0], bullet)


func test_timeout_disappears_bullet() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	assert_true(bullet.visible)
	bullet._on_timeout()
	assert_false(bullet.visible)


func test_body_entered_calls_enemy_shot() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: ShotNode = ShotNode.new()
	add_child_autoqfree(target)
	bullet._on_body_entered(target)
	assert_eq(target.enemy_shot_calls, 1)
	assert_true(bullet.visible)


func test_body_entered_static_body_disappears() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var wall: StaticBody3D = StaticBody3D.new()
	add_child_autoqfree(wall)
	bullet._on_body_entered(wall)
	assert_false(bullet.visible)


func test_area_entered_calls_enemy_shot_on_area() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: ShotArea = ShotArea.new()
	add_child_autoqfree(target)
	bullet._on_area_entered(target)
	assert_eq(target.enemy_shot_calls, 1)


func test_area_entered_calls_enemy_shot_on_area_parent() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	var target: ShotAreaParent = ShotAreaParent.new()
	add_child_autoqfree(target)
	bullet._on_area_entered(target.area)
	assert_eq(target.enemy_shot_calls, 1)


func test_confirm_hit_disappears() -> void:
	var bullet: EnemyBullet = _spawn_bullet()
	bullet.fire(Vector3(1, 0, 0), _first_type())
	bullet.confirm_hit()
	assert_false(bullet.visible)