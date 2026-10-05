extends GutTest

class FakeBase extends Node3D:
	var applied_angles: Vector3 = Vector3.ZERO
	var receivers: String = ""
	var receivers_array: Array[String] = []
	var order: int = 0

	func set_rotation_from_angles(angles: Vector3) -> void:
		applied_angles = angles


var group_node: Node3D
var entity_holder: Node3D


func before_each() -> void:
	group_node = Node3D.new()
	add_child_autoqfree(group_node)
	entity_holder = Node3D.new()
	group_node.add_child(entity_holder)


func _make_base() -> FakeBase:
	var base: FakeBase = FakeBase.new()
	entity_holder.add_child(base)
	return base


func test_apply_properties_applies_angles() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"angles": Vector3(90, 45, 0)}, base)
	assert_eq(base.applied_angles, Vector3(90, 45, 0))


func test_apply_properties_applies_receivers() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"receivers": "lever_a lever_b"}, base)
	assert_eq(base.receivers, "lever_a lever_b")
	assert_eq_deep(base.receivers_array, ["lever_a", "lever_b"] as Array[String])


func test_apply_properties_splits_receivers_dropping_empty_entries() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"receivers": "a  b"}, base)
	assert_eq_deep(base.receivers_array, ["a", "b"] as Array[String])


func test_apply_properties_single_receiver_gives_one_element() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"receivers": "only"}, base)
	assert_eq(base.receivers_array.size(), 1)
	assert_eq(base.receivers_array[0], "only")


func test_apply_properties_applies_order() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"order": 7}, base)
	assert_eq(base.order, 7)


func test_apply_properties_ignores_unknown_entry() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"foo": 123, "bar": "x"}, base)
	assert_eq(base.applied_angles, Vector3.ZERO)
	assert_eq(base.receivers, "")
	assert_eq_deep(base.receivers_array, [] as Array[String])
	assert_eq(base.order, 0)


func test_apply_properties_ignores_removed_target_name_key() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"target_name": "secret_door"}, base)
	assert_eq(base.receivers, "")
	assert_eq(base.applied_angles, Vector3.ZERO)


func test_apply_properties_empty_dict_leaves_defaults() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({}, base)
	assert_eq(base.applied_angles, Vector3.ZERO)
	assert_eq(base.order, 0)


func test_apply_properties_supports_all_keys() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({
		"angles": Vector3(10, 20, 30),
		"receivers": "door_a door_b",
		"order": 3,
	}, base)
	assert_eq(base.applied_angles, Vector3(10, 20, 30))
	assert_eq_deep(base.receivers_array, ["door_a", "door_b"] as Array[String])
	assert_eq(base.order, 3)


func test_apply_properties_overwrites_previous_values() -> void:
	var base: FakeBase = _make_base()
	FuncGodotUtils.apply_properties({"order": 1, "receivers": "a"}, base)
	FuncGodotUtils.apply_properties({"order": 9}, base)
	assert_eq(base.order, 9)
	assert_eq_deep(base.receivers_array, ["a"] as Array[String])