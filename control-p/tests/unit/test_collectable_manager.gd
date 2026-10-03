extends GutTest

const CollectableManagerScript: GDScript = preload(
	"res://autoloads/collectable_manager/collectable_manager.gd"
)

var manager: Node
var gold_scene: PackedScene
var emerald_scene: PackedScene


func _make_scene(_name: String) -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = _name
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func before_each() -> void:
	manager = CollectableManagerScript.new()
	gold_scene = _make_scene("GoldCollectable")
	emerald_scene = _make_scene("EmeraldCollectable")
	manager.all_collectables[&"key_gold"] = gold_scene
	manager.all_collectables[&"key_emerald"] = emerald_scene


func after_each() -> void:
	if is_instance_valid(manager):
		manager.free()


func test_nothing_is_acquired_at_the_start() -> void:
	assert_eq_deep(manager.acquired, [])


func test_get_collectable_returns_null_before_it_is_acquired() -> void:
	assert_null(manager.get_collectable(&"key_gold"))


func test_get_collectable_returns_null_for_an_unknown_id() -> void:
	manager.acquire(&"key_gold")
	assert_null(manager.get_collectable(&"key_unknown"))


func test_acquire_then_get_collectable_returns_the_scene() -> void:
	manager.acquire(&"key_gold")
	assert_eq(manager.get_collectable(&"key_gold"), gold_scene)


func test_acquire_keeps_the_acquired_ids_in_order() -> void:
	manager.acquire(&"key_gold")
	manager.acquire(&"key_emerald")
	assert_eq_deep(manager.acquired, [&"key_gold", &"key_emerald"])


func test_each_acquired_collectable_maps_to_its_own_scene() -> void:
	manager.acquire(&"key_gold")
	manager.acquire(&"key_emerald")
	assert_eq(manager.get_collectable(&"key_gold"), gold_scene)
	assert_eq(manager.get_collectable(&"key_emerald"), emerald_scene)


func test_acquiring_an_unknown_id_is_still_recorded() -> void:
	manager.acquire(&"key_unknown")
	assert_eq_deep(manager.acquired, [&"key_unknown"])
	assert_null(manager.get_collectable(&"key_unknown"))


func test_acquire_is_not_idempotent() -> void:
	manager.acquire(&"key_gold")
	manager.acquire(&"key_gold")
	assert_eq(manager.acquired.size(), 2)


func test_acquired_collectable_scenes_can_be_instantiated() -> void:
	manager.acquire(&"key_gold")
	var scene: PackedScene = manager.get_collectable(&"key_gold")
	var instance: Node3D = scene.instantiate()
	add_child_autoqfree(instance)
	assert_eq(instance.name, "GoldCollectable")