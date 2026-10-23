class_name Player
extends CharacterBody3D


@export_category("Settings")
@export var can_teleport: bool = true
@export var can_parry: bool = false
@export var receivers: String = "player"
@export var receivers_array: Array[String] = ["player"]
@export_category("References")
@export var collectable_wrapper: PackedScene
@export var game_ui: GameUI
@export var teleport_animator: TeleportAnimator
@export var health: HealthComponent
@export var movement: MovementComponent
@export var gun: GunComponent
@export var parry: ParryComponent
@export var grenade_launcher: GrenadeLauncherComponent
@export var death: DeathComponent
@export var use: UseComponent


func _ready() -> void:
	PlayerManager.alive_changed.emit(true)

	game_ui.max_health = health.max_health

	game_ui.set_interaction_visible(null, false)
	use.collided.connect(game_ui.set_interaction_visible.bind(true))
	use.uncollided.connect(game_ui.set_interaction_visible.bind(null, false))
	use.collided_cannot_use.connect(show_cannot_use)
	use.uncollided.connect(hide_cannot_use)

	health.died.connect(_on_died)
	health.health_changed.connect(game_ui.set_health)

	gun.bullet_shot.connect(game_ui.set_ammo)
	gun.bullet_type_changed.connect(game_ui.set_bullet_type)
	gun.bullet_type_upgraded.connect(game_ui.set_bullet_type)
	gun.bullet_type_upgraded.connect(_on_bullet_type_upgraded)

	game_ui.set_health.call_deferred(health.current_health)
	if PlayerManager.checkpoint:
		health.set_deferred("current_health", PlayerManager.checkpoint.health)

	for upgrade: Upgrade in PlayerManager.upgrades:
		upgrade._apply(self)

	var bullet_types: Array[BulletType] = PlayerManager.get_bullet_types()
	if PlayerManager.has_bullet_upgrade(PlayerManager.current_bullet_type):
		gun.set_bullet_type.call_deferred(PlayerManager.current_bullet_type)
		game_ui.set_ammo.call_deferred(PlayerManager.current_bullet_type, PlayerManager.current_bullet_type.remaining_ammo)
	else:
		if bullet_types.is_empty():
			return
		var first_bullet_type: BulletType = bullet_types[0]
		PlayerManager.current_bullet_type = first_bullet_type
		gun.set_bullet_type.call_deferred(PlayerManager.current_bullet_type)
		game_ui.set_bullet_type.call_deferred(first_bullet_type)
		game_ui.set_ammo.call_deferred(first_bullet_type, first_bullet_type.remaining_ammo)

	for bullet_type in bullet_types:
		if PlayerManager.has_bullet_upgrade(bullet_type):
			game_ui.set_ammo(bullet_type, bullet_type.remaining_ammo)


func restore_double_jump() -> void:
	movement.can_double_jump = true


func get_key(key: DoorKey) -> void:
	PlayerManager.keys_collected.append(key)


func get_thrown_up(force: float) -> void:
	if is_on_floor():
		velocity.y = force


func get_thrown(force_vec: Vector3) -> void:
	velocity = force_vec


func knockback_from(source_position: Vector3, force: float) -> void:
	var direction: Vector3 = (global_position - source_position).normalized()
	direction.y = 0
	velocity = direction * force
	velocity.y = force * 0.5


func shake_camera(duration: float, intensity: float, needs_floor: bool = true) -> void:
	if movement and movement.camera and (not needs_floor or is_on_floor()):
		movement.camera.shake_camera(duration, intensity)


func show_cannot_use(_collider: Node3D, reason: String) -> void:
	game_ui.show_cannot_use(reason)


func hide_cannot_use() -> void:
	game_ui.hide_cannot_use()


func has_key(key: DoorKey) -> bool:
	return key in PlayerManager.keys_collected


func animate_teleport() -> void:
	if teleport_animator:
		teleport_animator.animate()


# UPGRADES

func pickup_upgrade(upgrade: Upgrade) -> void:
	PlayerManager.unlock_upgrade(upgrade)
	upgrade._apply(self)
	upgrade._animation(self)


# AMMO

func pickup_ammo(type: BulletType, amount: int) -> bool:
	if type.remaining_ammo >= type.max_ammo_amount:
		return false
	
	type.remaining_ammo = mini(
			type.remaining_ammo + amount,
			type.max_ammo_amount
	)

	# print("Picked up ammo for type: " + str(type) + ", amount: " + str(amount) + ", remaining ammo: " + str(type.remaining_ammo))
	game_ui.set_ammo(type, type.remaining_ammo)
	
	return true


# LIFE

func take_damage(amount: float) -> void:
	shake_camera(0.1, 0.2, false)
	health.take_damage(amount)


func start_taking_damage(amount: float, every_x_seconds: float) -> void:
	health.start_take_damage_slowly(amount, every_x_seconds)


func stop_taking_damage() -> void:
	health.stop_take_damage_slowly()


func enemy_shot(bullet: EnemyBullet) -> void:
	bullet.collide()

	if can_parry and parry and parry.can_parry:
		parry.coyote_timer = parry.parry_window

		await get_tree().create_timer(parry.parry_window).timeout

		if bullet and not bullet.is_reflected:
			take_damage(bullet.current_type.damage)
			bullet.confirm_hit()
	else:
		take_damage(bullet.current_type.damage)
		bullet.confirm_hit()


# COLLECTABLES

func get_collectable(id: StringName) -> void:
	CollectableManager.acquire(id)
	
	var collectable_scene: PackedScene = CollectableManager.get_collectable(id)
	var model: CollectableWrapper = collectable_scene.instantiate()
	
	gun.sub_viewport_camera.add_child(model)
	
	var skeleton: Skeleton3D = gun.shooting_arm.skeleton
	if skeleton:
		model.external_skeleton = skeleton.get_path()
		model.bone_name = &"hand"
	
	var anim: AnimationPlayer = gun.shooting_arm.anim
	if anim and anim.has_animation(&"picked_collectable"):
		anim.animation_finished.connect(
			_on_animation_finished_picked_collectable.bind(model),
			ConnectFlags.CONNECT_ONE_SHOT
		)
		anim.play(&"picked_collectable")


# PRIVATE METHODS

# DEATH

func _on_died() -> void:
	death.handle_death()


# BULLET TYPE

func _on_bullet_type_upgraded(bullet_type: BulletType) -> void:
	PlayerManager.current_bullet_type = bullet_type


# COLLECTABLES

func _on_animation_finished_picked_collectable(
		_anim_name: StringName,
		model: CollectableWrapper,
) -> void:
	gun.shooting_arm.change_arm_from_changed(PlayerManager.current_bullet_type)
	model.queue_free()
