extends GutTest

var parent: Node3D
var bullet_scene: PackedScene


func _make_bullet_scene() -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = "PoolBullet"
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _hide_all_bullets(pool: BulletPool) -> void:
	for bullet: Node3D in pool.bullets:
		bullet.visible = false


func before_each() -> void:
	parent = Node3D.new()
	add_child_autoqfree(parent)
	bullet_scene = _make_bullet_scene()


func test_init_creates_default_instances() -> void:
	var pool: BulletPool = BulletPool.new(3, parent, bullet_scene)
	assert_eq(pool.bullets.size(), 3)
	await wait_physics_frames(2)


func test_get_bullet_returns_instance_and_marks_busy() -> void:
	var pool: BulletPool = BulletPool.new(3, parent, bullet_scene)
	var bullet: Node3D = pool.get_bullet()
	assert_not_null(bullet)
	assert_true(pool._busy_bullets.has(bullet))
	assert_eq(bullet.get_meta(&"bullet_pool"), pool)
	await wait_physics_frames(2)


func test_get_bullet_instantiates_more_when_pool_exhausted() -> void:
	var pool: BulletPool = BulletPool.new(1, parent, bullet_scene)
	_hide_all_bullets(pool)
	var first: Node3D = pool.get_bullet()
	var second: Node3D = pool.get_bullet()
	assert_eq(pool.bullets.size(), 2)
	assert_ne(first, second)
	await wait_physics_frames(2)


func test_release_bullet_allows_reuse() -> void:
	var pool: BulletPool = BulletPool.new(1, parent, bullet_scene)
	_hide_all_bullets(pool)
	var bullet: Node3D = pool.get_bullet()
	bullet.visible = false
	pool.release_bullet(bullet)
	assert_false(pool._busy_bullets.has(bullet))
	var reused: Node3D = pool.get_bullet()
	assert_eq(reused, bullet)
	await wait_physics_frames(2)


func test_find_idle_ignores_visible_bullets() -> void:
	var pool: BulletPool = BulletPool.new(3, parent, bullet_scene)
	_hide_all_bullets(pool)
	var first: Node3D = pool._find_idle_bullet()
	assert_not_null(first)
	first.visible = true
	var second: Node3D = pool._find_idle_bullet()
	assert_not_null(second)
	assert_ne(second, first)
	await wait_physics_frames(2)


func test_find_idle_ignores_busy_bullets() -> void:
	var pool: BulletPool = BulletPool.new(2, parent, bullet_scene)
	_hide_all_bullets(pool)
	var busy: Node3D = pool._find_idle_bullet()
	pool._busy_bullets[busy] = true
	var idle: Node3D = pool._find_idle_bullet()
	assert_ne(idle, busy)
	await wait_physics_frames(2)


func test_every_bullet_is_added_to_parent() -> void:
	var pool: BulletPool = BulletPool.new(4, parent, bullet_scene)
	await wait_physics_frames(2)
	assert_eq(parent.get_children().size(), 4)