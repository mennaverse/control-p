extends GutTest

const ShootingArmScript: Script = preload("res://entities/player/shooting_arm.gd")

var gun: GunComponent
var normal: BulletType
var flame: BulletType
var dense: BulletType
var _seeded_upgrades: Array[Upgrade] = []


func _make_type(type_name: StringName) -> BulletType:
	var bt: BulletType = BulletType.new()
	bt.type = type_name
	bt.available = false
	bt.remaining_ammo = 10
	bt.infinite_ammo = false
	return bt


func _seed_upgrade_for(bullet_type: BulletType) -> BulletUpgrade:
	var upgrade: BulletUpgrade = BulletUpgrade.new()
	upgrade.bullet_type = bullet_type
	PlayerManager.upgrades.append(upgrade)
	_seeded_upgrades.append(upgrade)
	return upgrade


func before_each() -> void:
	gun = GunComponent.new()
	normal = _make_type(&"normal")
	flame = _make_type(&"flame")
	dense = _make_type(&"dense")
	PlayerManager.current_bullet_type = null
	PlayerManager.current_bullet_type_index = 0


func after_each() -> void:
	for upgrade: Upgrade in _seeded_upgrades:
		PlayerManager.upgrades.erase(upgrade)
	_seeded_upgrades.clear()
	PlayerManager.current_bullet_type = null
	PlayerManager.current_bullet_type_index = 0
	if is_instance_valid(gun):
		gun.free()


func test_set_bullet_type_emits_changed() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	watch_signals(gun)
	gun.set_bullet_type(flame)
	assert_signal_emitted(gun, "bullet_type_changed")
	assert_signal_emitted_with_parameters(gun, "bullet_type_changed", [flame])
	assert_eq(PlayerManager.current_bullet_type, flame)
	assert_eq(PlayerManager.current_bullet_type_index, 1)


func test_set_bullet_type_from_upgrade_emits_upgraded() -> void:
	watch_signals(gun)
	gun.set_bullet_type(flame, true)
	assert_signal_emitted(gun, "bullet_type_upgraded")
	assert_signal_not_emitted(gun, "bullet_type_changed")


func test_has_ammo_true_when_ammo_available() -> void:
	PlayerManager.current_bullet_type = normal
	normal.remaining_ammo = 1
	assert_true(gun._has_ammo())


func test_has_ammo_false_when_no_current_type() -> void:
	PlayerManager.current_bullet_type = null
	assert_false(gun._has_ammo())


func test_has_ammo_false_when_ammo_empty() -> void:
	PlayerManager.current_bullet_type = normal
	normal.remaining_ammo = 0
	assert_false(gun._has_ammo())


func test_next_cycles_to_next_available() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	PlayerManager.current_bullet_type = normal
	PlayerManager.current_bullet_type_index = 0
	gun._bullet_type_next()
	assert_eq(PlayerManager.current_bullet_type, flame)
	assert_eq(PlayerManager.current_bullet_type_index, 1)


func test_previous_cycles_backward() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	_seed_upgrade_for(dense)
	PlayerManager.current_bullet_type = dense
	PlayerManager.current_bullet_type_index = 2
	gun._bullet_type_previous()
	assert_eq(PlayerManager.current_bullet_type, flame)


func test_next_wraps_to_first_available() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	_seed_upgrade_for(dense)
	PlayerManager.current_bullet_type = dense
	PlayerManager.current_bullet_type_index = 2
	gun._bullet_type_next()
	assert_eq(PlayerManager.current_bullet_type, normal)


func test_previous_wraps_to_last_available() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	PlayerManager.current_bullet_type = normal
	PlayerManager.current_bullet_type_index = 0
	gun._bullet_type_previous()
	assert_eq(PlayerManager.current_bullet_type, flame)


func test_next_does_not_change_when_no_other_available() -> void:
	_seed_upgrade_for(normal)
	PlayerManager.current_bullet_type = normal
	PlayerManager.current_bullet_type_index = 0
	gun._bullet_type_next()
	assert_eq(PlayerManager.current_bullet_type, normal)


func test_previous_does_not_change_when_no_other_available() -> void:
	_seed_upgrade_for(dense)
	PlayerManager.current_bullet_type = dense
	PlayerManager.current_bullet_type_index = 0
	gun._bullet_type_previous()
	assert_eq(PlayerManager.current_bullet_type, dense)


func test_handle_input_selects_ammo_action_type() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	gun.recalculate_bullet_types()
	PlayerManager.current_bullet_type = normal
	PlayerManager.current_bullet_type_index = 0
	Input.action_press(&"ammo_flame")
	var event: InputEventAction = InputEventAction.new()
	event.action = &"ammo_flame"
	event.pressed = true
	gun._handle_bullet_type_input(event)
	assert_eq(PlayerManager.current_bullet_type, flame)
	Input.action_release(&"ammo_flame")


func test_handle_input_ammo_next_action() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	PlayerManager.current_bullet_type = normal
	PlayerManager.current_bullet_type_index = 0
	Input.action_press(&"ammo_next")
	var event: InputEventAction = InputEventAction.new()
	event.action = &"ammo_next"
	event.pressed = true
	gun._handle_bullet_type_input(event)
	assert_eq(PlayerManager.current_bullet_type, flame)
	Input.action_release(&"ammo_next")


func test_handle_input_ammo_previous_action() -> void:
	_seed_upgrade_for(normal)
	_seed_upgrade_for(flame)
	PlayerManager.current_bullet_type = flame
	PlayerManager.current_bullet_type_index = 1
	Input.action_press(&"ammo_previous")
	var event: InputEventAction = InputEventAction.new()
	event.action = &"ammo_previous"
	event.pressed = true
	gun._handle_bullet_type_input(event)
	assert_eq(PlayerManager.current_bullet_type, normal)
	Input.action_release(&"ammo_previous")


func test_shoot_consumes_ammo_and_emits_bullet_shot() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autoqfree(holder)
	var arm: ShootingArm = double(ShootingArmScript).new()
	holder.add_child(arm)
	gun.shooting_arm = arm
	var cam: Camera3D = Camera3D.new()
	holder.add_child(cam)
	gun.camera = cam
	gun.muzzle = Marker3D.new()
	holder.add_child(gun.muzzle)
	holder.add_child(gun)
	var bt: BulletType = BulletManager.types[0]
	gun.set_bullet_type(bt)
	bt.remaining_ammo = 10
	bt.infinite_ammo = false
	var previous_infinite: bool = BulletManager.infinite_ammo_general
	BulletManager.infinite_ammo_general = false
	watch_signals(gun)
	gun.shoot()
	assert_eq(bt.remaining_ammo, 9)
	assert_signal_emitted(gun, "bullet_shot")
	assert_signal_emitted_with_parameters(gun, "bullet_shot", [bt, 9])
	BulletManager.infinite_ammo_general = previous_infinite


func test_shoot_does_nothing_when_out_of_ammo() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autoqfree(holder)
	var arm: ShootingArm = double(ShootingArmScript).new()
	holder.add_child(arm)
	gun.shooting_arm = arm
	var cam: Camera3D = Camera3D.new()
	holder.add_child(cam)
	gun.camera = cam
	gun.muzzle = Marker3D.new()
	holder.add_child(gun.muzzle)
	holder.add_child(gun)
	var bt: BulletType = BulletManager.types[0]
	gun.set_bullet_type(bt)
	bt.remaining_ammo = 0
	watch_signals(gun)
	gun.shoot()
	assert_signal_not_emitted(gun, "bullet_shot")


func test_shoot_does_nothing_when_arm_hidden() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autoqfree(holder)
	var arm: ShootingArm = double(ShootingArmScript).new()
	holder.add_child(arm)
	arm.arm_hidden = true
	gun.shooting_arm = arm
	var cam: Camera3D = Camera3D.new()
	holder.add_child(cam)
	gun.camera = cam
	gun.muzzle = Marker3D.new()
	holder.add_child(gun.muzzle)
	holder.add_child(gun)
	var bt: BulletType = BulletManager.types[0]
	gun.set_bullet_type(bt)
	bt.remaining_ammo = 10
	watch_signals(gun)
	gun.shoot()
	assert_eq(bt.remaining_ammo, 10)
	assert_signal_not_emitted(gun, "bullet_shot")
