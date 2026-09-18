extends GutTest

const PlayerScript: Script = preload("res://entities/player/player.gd")
const GameUIScript: Script = preload("res://entities/player/game_ui/game_ui.gd")

var _off_tree_nodes: Array[Node] = []


func _make_player_with_health(current: float) -> Player:
	var player: Player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(player)
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 100.0
	health.initial_health = current
	add_child_autoqfree(health)
	player.health = health
	return player


func _make_player_with_game_ui() -> Player:
	var player: Player = _make_player_with_health(100.0)
	var ui: GameUI = double(GameUIScript).new()
	_off_tree_nodes.append(ui)
	player.game_ui = ui
	return player


func after_each() -> void:
	for node: Node in _off_tree_nodes:
		if is_instance_valid(node):
			node.free()
	_off_tree_nodes.clear()


func test_health_pickup_can_pickup_when_hurt() -> void:
	var player: Player = _make_player_with_health(50.0)
	var pickup: HealthPickup = HealthPickup.new()
	assert_true(pickup._can_pickup(player))


func test_health_pickup_can_not_pickup_at_full_health() -> void:
	var player: Player = _make_player_with_health(100.0)
	var pickup: HealthPickup = HealthPickup.new()
	assert_false(pickup._can_pickup(player))


func test_health_pickup_overheal_allows_pickup_at_full_health() -> void:
	var player: Player = _make_player_with_health(100.0)
	var pickup: HealthPickup = HealthPickup.new()
	pickup.overheal = true
	assert_true(pickup._can_pickup(player))


func test_health_pickup_apply_heals_player_and_returns_true() -> void:
	var player: Player = _make_player_with_health(50.0)
	var pickup: HealthPickup = HealthPickup.new()
	pickup.heal_amount = 25.0
	assert_true(pickup._apply(player))
	assert_eq(player.health.current_health, 75.0)


func test_health_pickup_apply_overheal_goes_above_max() -> void:
	var player: Player = _make_player_with_health(100.0)
	var pickup: HealthPickup = HealthPickup.new()
	pickup.heal_amount = 25.0
	pickup.overheal = true
	assert_true(pickup._apply(player))
	assert_eq(player.health.current_health, 125.0)


func test_health_pickup_defaults() -> void:
	var pickup: HealthPickup = HealthPickup.new()
	assert_eq(pickup.heal_amount, 25.0)
	assert_false(pickup.overheal)


func test_ammo_pickup_rejects_type_not_in_manager() -> void:
	var player: Player = _make_player_with_health(100.0)
	var pickup: AmmoPickup = AmmoPickup.new()
	pickup.bullet_type = BulletType.new()
	pickup.amount = 10
	assert_false(pickup._can_pickup(player))
	assert_false(pickup._apply(player))


func test_ammo_pickup_apply_adds_ammo() -> void:
	var target_type: BulletType = BulletManager.types[0]
	var previous_ammo: int = target_type.remaining_ammo
	target_type.remaining_ammo = 10
	target_type.max_ammo_amount = 50
	var player: Player = _make_player_with_game_ui()
	var pickup: AmmoPickup = AmmoPickup.new()
	pickup.bullet_type = target_type
	pickup.amount = 30
	assert_true(pickup._apply(player))
	assert_eq(target_type.remaining_ammo, 40)
	target_type.remaining_ammo = previous_ammo


func test_ammo_pickup_apply_clamps_at_max() -> void:
	var target_type: BulletType = BulletManager.types[0]
	var previous_ammo: int = target_type.remaining_ammo
	target_type.remaining_ammo = 40
	target_type.max_ammo_amount = 50
	var player: Player = _make_player_with_game_ui()
	var pickup: AmmoPickup = AmmoPickup.new()
	pickup.bullet_type = target_type
	pickup.amount = 30
	assert_true(pickup._apply(player))
	assert_eq(target_type.remaining_ammo, 50)
	target_type.remaining_ammo = previous_ammo


func test_ammo_pickup_can_pickup_false_when_full() -> void:
	var target_type: BulletType = BulletManager.types[0]
	var previous_ammo: int = target_type.remaining_ammo
	target_type.remaining_ammo = 50
	target_type.max_ammo_amount = 50
	var player: Player = _make_player_with_health(100.0)
	var pickup: AmmoPickup = AmmoPickup.new()
	pickup.bullet_type = target_type
	assert_false(pickup._can_pickup(player))
	assert_false(pickup._apply(player))
	target_type.remaining_ammo = previous_ammo