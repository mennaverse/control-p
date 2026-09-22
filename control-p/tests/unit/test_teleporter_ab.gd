extends GutTest


class CanTeleportBody extends CharacterBody3D:
	var can_teleport: bool = true


func _build_teleporter(name: String) -> TeleporterAB:
	var teleporter: TeleporterAB = TeleporterAB.new()
	teleporter.name = name
	teleporter.teleporter_name = "tp_pair"
	var shape: CollisionShape3D = CollisionShape3D.new()
	teleporter.collision = shape
	teleporter.add_child(shape)
	var model: Node3D = Node3D.new()
	teleporter.models[TeleporterAB.TeleporterColor.BLUE] = model
	teleporter.selected_model = TeleporterAB.TeleporterColor.BLUE
	teleporter.model = model
	teleporter.add_child(model)
	add_child_autoqfree(teleporter)
	teleporter.add_to_group("teleports")
	return teleporter


func _link_pair(first: TeleporterAB, second: TeleporterAB) -> void:
	await wait_physics_frames(1)


func test_find_matching_teleporter_links_pair() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	var second: TeleporterAB = _build_teleporter("tp_b")
	await _link_pair(first, second)
	assert_eq(first.target_teleporter, second)
	assert_eq(second.target_teleporter, first)


func test_find_matching_teleporter_ignores_same_name_node() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	await _link_pair(first, first)
	assert_null(first.target_teleporter)


func test_enable_and_disable_toggle_collision() -> void:
	var teleporter: TeleporterAB = _build_teleporter("tp_a")
	teleporter.collision.disabled = false
	teleporter.disable()
	assert_true(teleporter.collision.disabled)
	teleporter.enable()
	assert_false(teleporter.collision.disabled)


func test_body_entered_teleports_body_to_target() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	var second: TeleporterAB = _build_teleporter("tp_b")
	await _link_pair(first, second)
	first.global_position = Vector3(1, 2, 3)
	second.global_position = Vector3(9, 4, 1)
	var body: CanTeleportBody = CanTeleportBody.new()
	add_child_autoqfree(body)
	body.global_position = Vector3.ZERO
	first._on_body_entered(body)
	assert_eq(body.global_position, second.global_position)
	assert_eq(body.global_rotation, second.global_rotation)


func test_one_way_teleport_disables_both_teleporters() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	var second: TeleporterAB = _build_teleporter("tp_b")
	first.one_way = true
	await _link_pair(first, second)
	var body: CanTeleportBody = CanTeleportBody.new()
	add_child_autoqfree(body)
	first._on_body_entered(body)
	assert_true(first.collision.disabled)
	assert_true(second.collision.disabled)


func test_two_way_teleport_keeps_both_enabled() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	var second: TeleporterAB = _build_teleporter("tp_b")
	first.one_way = false
	second.one_way = false
	await _link_pair(first, second)
	var body: CanTeleportBody = CanTeleportBody.new()
	add_child_autoqfree(body)
	first._on_body_entered(body)
	assert_false(first.collision.disabled)
	assert_false(second.collision.disabled)
	first._on_body_exited(body)
	assert_false(first.collision.disabled)
	assert_false(second.collision.disabled)


func test_body_without_teleport_ability_is_ignored() -> void:
	var first: TeleporterAB = _build_teleporter("tp_a")
	var second: TeleporterAB = _build_teleporter("tp_b")
	await _link_pair(first, second)
	first.global_position = Vector3(1, 2, 3)
	second.global_position = Vector3(9, 4, 1)
	var body: CharacterBody3D = CharacterBody3D.new()
	add_child_autoqfree(body)
	body.global_position = Vector3.ZERO
	first._on_body_entered(body)
	assert_eq(body.global_position, Vector3.ZERO)