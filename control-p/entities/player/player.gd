class_name Player
extends CharacterBody3D


signal upgraded_bullet(type: GameEnums.BulletTypes)

@export_category("Settings")
@export var can_teleport: bool = true
@export var can_parry: bool = false
@export var target_name: String = "player"
@export_category("References")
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


func has_bullet_type(type: GameEnums.BulletTypes) -> bool:
	return gun.has_ammo_type[type]


func pickup_upgrade(upgrade: Node3D) -> void:
	if upgrade is UpgradeBullet:
		gun.has_ammo_type[upgrade.bullet_type] = true
		gun.set_ammo(upgrade.bullet_type)
		# TODO: play animation for new arm
		upgraded_bullet.emit(upgrade.bullet_type)
	elif upgrade is UpgradeBody:
		if upgrade.body_upgrade == UpgradeBody.BodyUpgrades.DOUBLE_JUMP:
			player.has_double_jump = true
		elif upgrade.body_upgrade == UpgradeBody.BodyUpgrades.PARRY:
			can_parry = true
			if parry.anim.has_animation(&"picked_up"):
				gun.shooting_arm.hide_arm()
				parry.parry_arm.show()
				parry.anim.play(&"picked_up")
				await parry.anim.animation_finished
				gun.shooting_arm.show_arm()
				parry.parry_arm.hide()
		elif upgrade.body_upgrade == UpgradeBody.BodyUpgrades.GRENADE_LAUNCHER:
			grenade_launcher.has_grenade_launcher = true


func pickup_ammo(type: GameEnums.BulletTypes, amount: int) -> bool:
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


func take_damage(amount: int) -> void:
	health.take_damage(amount)


func start_taking_damage(amount: int, every_x_seconds: float) -> void:
	health.start_take_damage_slowly(amount, every_x_seconds)


func stop_taking_damage() -> void:
	health.stop_take_damage_slowly()
