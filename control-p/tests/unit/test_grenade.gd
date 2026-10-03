extends GutTest

const GrenadeScript: GDScript = preload("res://entities/grenade/grenade.gd")
const PlayerScript: GDScript = preload("res://entities/player/player.gd")

var _off_tree_nodes: Array[Node] = []
var grenade: Grenade
var player: Player


func before_each() -> void:
	grenade = partial_double(GrenadeScript).new()
	stub(grenade, "explode").to_do_nothing()
	_off_tree_nodes.append(grenade)

	player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(player)


func after_each() -> void:
	for node: Node in _off_tree_nodes:
		if is_instance_valid(node):
			node.free()
	_off_tree_nodes.clear()


func _make_player() -> Player:
	player.add_to_group(&"player")
	return player


func _make_body(_not_explodable: bool = false) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	_off_tree_nodes.append(body)
	if _not_explodable:
		body.add_to_group(&"not_explodable")
	return body


func _make_area(_not_explodable: bool = false) -> Area3D:
	var area: Area3D = Area3D.new()
	_off_tree_nodes.append(area)
	if _not_explodable:
		area.add_to_group(&"not_explodable")
	return area


func test_a_grenade_has_the_explosion_defaults() -> void:
	assert_eq(grenade.explosion_radius, 5.0)
	assert_eq(grenade.explosion_force, 12.0)
	assert_eq(grenade.damage, 32)
	assert_eq(grenade.fuse_time, 2.0)


func test_a_grenade_ignores_the_player_on_contact() -> void:
	grenade._on_body_entered(_make_player())
	assert_eq(get_call_count(grenade, "explode"), 0)


func test_a_grenade_explodes_on_a_regular_body() -> void:
	grenade._on_body_entered(_make_body())
	assert_eq(get_call_count(grenade, "explode"), 1)


func test_a_grenade_explodes_on_a_rigid_body() -> void:
	var body: RigidBody3D = RigidBody3D.new()
	_off_tree_nodes.append(body)
	grenade._on_body_entered(body)
	assert_eq(get_call_count(grenade, "explode"), 1)


func test_a_grenade_ignores_a_body_marked_not_explodable() -> void:
	grenade._on_body_entered(_make_body(true))
	assert_eq(get_call_count(grenade, "explode"), 0)


func test_a_grenade_ignores_the_player_even_when_it_is_explodable() -> void:
	var enemy_player: Player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(enemy_player)
	grenade._on_body_entered(enemy_player)
	assert_eq(get_call_count(grenade, "explode"), 0)


func test_a_grenade_explodes_on_a_regular_area() -> void:
	grenade._on_area_entered(_make_area())
	assert_eq(get_call_count(grenade, "explode"), 1)


func test_a_grenade_ignores_an_area_marked_not_explodable() -> void:
	grenade._on_area_entered(_make_area(true))
	assert_eq(get_call_count(grenade, "explode"), 0)