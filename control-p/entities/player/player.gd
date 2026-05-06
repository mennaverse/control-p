class_name Player
extends CharacterBody3D


@export_category("Settings")
@export var can_teleport: bool = true
@export var can_parry: bool = false
@export var target_name: String = "player"
@export_category("References")
@export var collectable_wrapper: PackedScene
@export var game_ui: GameUI
@export var health: HealthComponent
@export var movement: MovementComponent
@export var gun: GunComponent
@export var parry: ParryComponent
@export var grenade_launcher: GrenadeLauncherComponent

var keys: Array[String] = []


func _ready() -> void:
	game_ui.max_health = health.max_health
	
	health.health_changed.connect(game_ui.set_health)
	gun.bullet_type_changed.connect(game_ui.set_bullet_type)
	
	gun.bullet_type_changed.connect(_on_bullet_type_changed)
	gun.bullet_type_upgraded.connect(_on_bullet_type_upgraded)
	
	gun.set_bullet_type(PlayerManager.current_arm)


func restore_double_jump() -> void:
	movement.can_double_jump = true


func get_key(key: String) -> void:
	keys.append(key)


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


func shake_camera(duration: float, intensity: float) -> void:
	if movement and movement.camera and is_on_floor():
		movement.camera.shake_camera(duration, intensity)


func has_key(key: String) -> bool:
	return key in keys

# UPGRADES

func pickup_upgrade(upgrade: Upgrade) -> void:
	PlayerManager.unlock_upgrade(upgrade)
	upgrade._apply(self)
	upgrade._animation(self)


# AMMO

func pickup_ammo(type: BulletType, amount: int) -> bool:
	var can_collect: bool = true
	
	if type.remaining_ammo == type.max_ammo_amount:
		can_collect = false
		return can_collect
	
	type.remaining_ammo += amount
	type.remaining_ammo = mini(
			type.remaining_ammo,
			type.max_ammo_amount
	)
	
	return can_collect


# LIFE

func take_damage(amount: float) -> void:
	health.take_damage(amount)


func start_taking_damage(amount: float, every_x_seconds: float) -> void:
	health.start_take_damage_slowly(amount, every_x_seconds)


func stop_taking_damage() -> void:
	health.stop_take_damage_slowly()


func enemy_shot(bullet: EnemyBullet) -> void:
	bullet.collide()

	var rules: Array[BulletDamageRule] = bullet.current_type.damage_rules.filter(func(r: BulletDamageRule) -> bool:
		return r.enemy_type == null or r.enemy_type == bullet.shooter.enemy_type
	)

	if can_parry and parry and parry.can_parry:
		parry.coyote_timer = parry.parry_window

		await get_tree().create_timer(parry.parry_window).timeout

		if bullet and not bullet.is_reflected:
			for rule in rules:
				take_damage(rule.calculate_damage())
			bullet.confirm_hit()
	else:
		for rule in rules:
			take_damage(rule.calculate_damage())
		bullet.confirm_hit()

# COLLECTABLES

func get_collectable(id: StringName) -> void:
	CollectableManager.acquire(id)
	
	var collectable_scene: PackedScene = CollectableManager.get_collectable(id)
	var model: CollectableWrapper = collectable_scene.instantiate()
	
	gun.sub_viewport_camera.add_child(model)
	
	model.external_skeleton = gun.shooting_arm.skeleton.get_path()
	model.bone_name = &"hand"
	
	var anim: AnimationPlayer = gun.shooting_arm.anim
	if anim.has_animation(&"picked_collectable"):
		anim.play(&"picked_collectable")
	anim.animation_finished.connect(_on_animation_finished_picked_collectable.bind(model))


# PRIVATE METHODS

# UPGRADES


func _play_upgrade_body_animation(upgrade: Upgrade) -> void:
	upgrade._animation(self)


# BULLET TYPE

func _on_bullet_type_changed(bullet_type: BulletType) -> void:
	PlayerManager.current_arm = bullet_type


func _on_bullet_type_upgraded(bullet_type: BulletType) -> void:
	PlayerManager.current_arm = bullet_type


# COLLECTABLES

func _on_animation_finished_picked_collectable(
		_anim_name: StringName,
		model: CollectableWrapper,
) -> void:
	gun.shooting_arm.change_arm_from_changed(PlayerManager.current_arm)
	model.queue_free()
	gun.shooting_arm.anim.animation_finished.disconnect(_on_animation_finished_picked_collectable)
