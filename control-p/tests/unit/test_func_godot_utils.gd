extends GutTest

class FakeBase extends Node3D:
	var applied_angles: Vector3 = Vector3.ZERO
	var target_name: String = ""

	func set_rotation_from_angles(angles: Vector3) -> void:
		applied_angles = angles


func test_apply_properties_applies_angles() -> void:
	var base: FakeBase = FakeBase.new()
	add_child_autoqfree(base)
	FuncGodotUtils.apply_properties({"angles": Vector3(90, 45, 0)}, base)
	assert_eq(base.applied_angles, Vector3(90, 45, 0))


func test_apply_properties_applies_target_name() -> void:
	var base: FakeBase = FakeBase.new()
	add_child_autoqfree(base)
	FuncGodotUtils.apply_properties({"target_name": "secret_door"}, base)
	assert_eq(base.target_name, "secret_door")


func test_apply_properties_ignores_unknown_entry() -> void:
	var base: FakeBase = FakeBase.new()
	add_child_autoqfree(base)
	FuncGodotUtils.apply_properties({"foo": 123, "bar": "x"}, base)
	assert_eq(base.applied_angles, Vector3.ZERO)
	assert_eq(base.target_name, "")


func test_apply_properties_supports_both_keys() -> void:
	var base: FakeBase = FakeBase.new()
	add_child_autoqfree(base)
	FuncGodotUtils.apply_properties({
		"angles": Vector3(10, 20, 30),
		"target_name": "target",
	}, base)
	assert_eq(base.applied_angles, Vector3(10, 20, 30))
	assert_eq(base.target_name, "target")