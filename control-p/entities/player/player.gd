class_name Player
extends CharacterBody3D


signal upgraded_bullet(type: Bullet.Types)

@export_category("Settings")
@export var can_teleport: bool = true
@export var can_parry: bool = false
@export var target_name: String = "player"
@export_category("References")
@export var collectable_wrapper: PackedScene
@export var game_ui: GameUI
@export var health: HealthComponent
@export var player: PlayerComponent
@export var gun: GunComponent
@export var parry: ParryComponent
@export var grenade_launcher: GrenadeLauncherComponent


func _ready() -> void:
	game_ui.max_health = health.max_health
	
	health.health_changed.connect(game_ui.set_health)
	gun.bullet_type_changed.connect(game_ui.set_bullet_type)
	
	gun.bullet_type_changed.connect(_on_bullet_type_changed)
	gun.bullet_type_upgraded.connect(_on_bullet_type_upgraded)
	
	# SET UPGRADES AND BULLET TYPE
	_set_start_upgrades()
	gun.set_ammo(PlayerManager.current_arm)


func set_movement_enabled(enabled: bool = true) -> void:
	player.can_move = enabled


func restore_double_jump() -> void:
	player.can_double_jump = true


func get_key(key: String) -> void:
	player.keys.append(key)


func get_thrown_up(force: float) -> void:
	if is_on_floor():
		velocity.y = force


func get_thrown(force_vec: Vector3) -> void:
	velocity = force_vec


func has_bullet_type(type: Bullet.Types) -> bool:
	return gun.has_ammo_type[type]


# UPGRADES

func pickup_upgrade(upgrade: Node3D) -> void:
	if upgrade is UpgradeBullet:
		_set_upgraded(upgrade.upgrade_name)
		_upgrade_bullet(upgrade.bullet_type)
		gun.set_ammo(upgrade.bullet_type, true)
	elif upgrade is UpgradeBody:
		_set_upgraded(upgrade.upgrade_name)
		_upgrade_body(upgrade.body_upgrade)
		_play_upgrade_body_animation(upgrade.body_upgrade)


# AMMO

func pickup_ammo(type: Bullet.Types, amount: int) -> bool:
	var can_collect: bool = true
	
	if gun.remaining_amount_ammo[type] == gun.max_amount_ammo[type]:
		can_collect = false
		return can_collect
	
	gun.remaining_amount_ammo[type] += amount
	gun.remaining_amount_ammo[type] = mini(
			gun.remaining_amount_ammo[type],
			gun.max_amount_ammo[type]
	)
	
	return can_collect


# LIFE

func take_damage(amount: int) -> void:
	health.take_damage(amount)


func start_taking_damage(amount: int, every_x_seconds: float) -> void:
	health.start_take_damage_slowly(amount, every_x_seconds)


func stop_taking_damage() -> void:
	health.stop_take_damage_slowly()


# COLLECTABLES

func get_collectable(id: StringName) -> void:
	CollectableManager.acquire(id)
	
	var collectable: Collectable = CollectableManager.get_collectable(id)
	var model: CollectableWrapper = collectable_wrapper.instantiate()
	
	model.collectable = collectable
	gun.sub_viewport_camera.add_child(model)
	
	model.external_skeleton = gun.shooting_arm.skeleton.get_path()
	model.bone_name = &"hand"
	
	var anim: AnimationPlayer = gun.shooting_arm.anim
	anim.play(&"picked_collectable")
	anim.animation_finished.connect(_on_animation_finished_picked_collectable.bind(model))


# PRIVATE METHODS

# UPGRADES

func _set_start_upgrades() -> void:
	for up: int in PlayerManager.UpgradeNames.values():
		if PlayerManager.upgrades[up]:
			match up:
				PlayerManager.UpgradeNames.BULLET_TYPE_FLAME:
					_upgrade_bullet(Bullet.Types.FLAME)
				PlayerManager.UpgradeNames.BULLET_TYPE_DENSE:
					_upgrade_bullet(Bullet.Types.DENSE)
				PlayerManager.UpgradeNames.BULLET_TYPE_ELECTRIC:
					_upgrade_bullet(Bullet.Types.ELECTRIC)
				PlayerManager.UpgradeNames.BODY_DOUBLE_JUMP:
					_upgrade_body(UpgradeBody.BodyUpgrades.DOUBLE_JUMP)
				PlayerManager.UpgradeNames.BODY_PARRY:
					_upgrade_body(UpgradeBody.BodyUpgrades.PARRY)
				PlayerManager.UpgradeNames.BODY_GRENADE_LAUNCHER:
					_upgrade_body(UpgradeBody.BodyUpgrades.GRENADE_LAUNCHER)


func _upgrade_bullet(bullet_type: Bullet.Types) -> void:
	gun.has_ammo_type[bullet_type] = true
	upgraded_bullet.emit(bullet_type)


func _play_upgrade_body_animation(body_upgrade: UpgradeBody.BodyUpgrades) -> void:
	match body_upgrade:
		UpgradeBody.BodyUpgrades.GRENADE_LAUNCHER: pass
		UpgradeBody.BodyUpgrades.DOUBLE_JUMP: pass
		UpgradeBody.BodyUpgrades.PARRY:
			if parry.anim.has_animation(&"picked_up"):
				gun.shooting_arm.hide_arm()
				parry.parry_arm.show()
				parry.anim.play(&"picked_up")
				await parry.anim.animation_finished
				gun.shooting_arm.show_arm()
				parry.parry_arm.hide()


func _upgrade_body(body_upgrade: UpgradeBody.BodyUpgrades) -> void:
	if body_upgrade == UpgradeBody.BodyUpgrades.DOUBLE_JUMP:
		player.has_double_jump = true
	elif body_upgrade == UpgradeBody.BodyUpgrades.PARRY:
		can_parry = true
	elif body_upgrade == UpgradeBody.BodyUpgrades.GRENADE_LAUNCHER:
		grenade_launcher.has_grenade_launcher = true


func _set_upgraded(upgrade_name: PlayerManager.UpgradeNames) -> void:
	PlayerManager.acquire_upgrade(upgrade_name)


# BULLET TYPE

func _on_bullet_type_changed(bullet_type: Bullet.Types) -> void:
	PlayerManager.current_arm = bullet_type


func _on_bullet_type_upgraded(bullet_type: Bullet.Types) -> void:
	PlayerManager.current_arm = bullet_type


# COLLECTABLES

func _on_animation_finished_picked_collectable(
		_anim_name: StringName,
		model: CollectableWrapper,
) -> void:
	gun.shooting_arm.change_arm_from_changed(PlayerManager.current_arm)
	model.queue_free()
	gun.shooting_arm.anim.animation_finished.disconnect(_on_animation_finished_picked_collectable)
