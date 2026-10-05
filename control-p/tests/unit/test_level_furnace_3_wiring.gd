extends GutTest

const LEVEL: String = "res://levels/level_furnace_3/level_furnace_3.tscn"
const WOODEN_DOOR: String = "NavigationRegion3D/FuncGodotMap/entity_16_wooden_door"
const CHECKPOINT: String = "NavigationRegion3D/FuncGodotMap/entity_89_checkpoint"


func _load_level() -> Node:
	var packed: PackedScene = load(LEVEL)
	var root: Node = packed.instantiate()
	add_child_autoqfree(root)
	return root


func test_wooden_door_activator_reaches_the_post_boss_checkpoint() -> void:
	var root: Node = _load_level()

	var door: WoodenDoor = root.get_node_or_null(WOODEN_DOOR)
	assert_not_null(door, "wooden door not found")

	var breakable: BreakableActivator = door.breakable_activator
	assert_not_null(breakable, "breakable activator not assigned")
	assert_true(breakable.enabled)
	assert_eq(breakable.emitters, "checkpoint_post_boss")
	assert_eq(breakable.object, door, "breakable activator does not watch the door")

	var checkpoint: Checkpoint = root.get_node_or_null(CHECKPOINT)
	assert_not_null(checkpoint, "post boss checkpoint not found")

	var activator: Activator = breakable.activator
	assert_not_null(activator, "BreakableActivator has no Activator")
	assert_eq(activator.emitters, "checkpoint_post_boss")
	assert_eq(activator.targets, [checkpoint], "activator is not linked to the checkpoint")


func test_wooden_door_broken_signal_is_wired_to_the_activator() -> void:
	var root: Node = _load_level()

	var door: WoodenDoor = root.get_node_or_null(WOODEN_DOOR)
	var breakable: BreakableActivator = door.breakable_activator

	assert_true(
		door.broken.is_connected(Callable(breakable, "_on_broken")),
		"the door being broken will not trigger the checkpoint"
	)
	assert_true(
		breakable.activator.state_restored.is_connected(Callable(breakable, "_on_state_restored"))
	)
