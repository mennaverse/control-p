@tool
class_name EnemyBossFurnace
extends BossBase


signal rotation_finished()

@export_category("Properties")
@export var gravity: float = 10.0

@export_category("References")
@export var shooting_muzzles: Node3D
@export var wall_collide_area: Area3D
@export var player_bouncing_areas: Array[Area3D] = []

var _rotation_requested: float = 0.0
var _is_rotation_requested: bool = false
var _shoot_fire_timer: float = 0.0
var _shoot_muzzle_container: Node3D
var _shoot_muzzles: Array[Node3D] = []
var _shoot_current_muzzle_index: int = 0


func _ready() -> void:
	if animation_player.has_animation(&"dead"):
		animation_player.play(&"dead")

	for area in player_bouncing_areas:
		area.body_entered.connect(_on_player_bounce_area_entered)


func _process(_delta: float) -> void:
	if not enabled:
		return

	if _is_rotation_requested:
		rotation.y = lerp_angle(rotation.y, _rotation_requested, 0.2)
		if abs(rotation.y - _rotation_requested) < 0.01:
			rotation.y = _rotation_requested
			_is_rotation_requested = false
			rotation_finished.emit()


func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	
	if not is_on_floor():
		velocity.y -= gravity

	move_and_slide()


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	var damage_rules: Array[BulletDamageRule] = bullet.current_type.damage_rules.filter(
		func(r: BulletDamageRule) -> bool:
			return r.enemy_type == null or r.enemy_type == boss_type
	)

	for rule in damage_rules:
		health.take_damage(rule.calculate_damage() * bullet.reflected_damage_multiplier)

	bullet.confirm_hit()


# func shot(bullet: Bullet) -> void:
	# health.take_damage(get_damage_for_bullet(bullet))
	# pass


func request_rotation_towards_player() -> void:
	if not player:
		return

	var direction: Vector3 = (player.global_position - global_position).normalized()
	direction.y = 0

	_rotation_requested = atan2(direction.x, direction.z)
	_is_rotation_requested = true


func _enter_shooting() -> void:
	if not _shoot_muzzle_container and shooting_muzzles:
		_shoot_muzzle_container = shooting_muzzles
		for muzzle in _shoot_muzzle_container.get_children():
			if muzzle is Node3D:
				_shoot_muzzles.append(muzzle)


func _exit_shooting() -> void:
	_shoot_fire_timer = 0.0


func _shoot(properties: Dictionary[String, Variant]) -> void:
	if _shoot_muzzles.is_empty():
		return

	var muzzles_to_shoot: Array[Node3D] = []
	if properties.get("fire_all_at_once", false):
		for muzzle in _shoot_muzzles:
			muzzles_to_shoot.append(muzzle)
	else:
		var muzzle: Node3D = _shoot_muzzles[_shoot_current_muzzle_index]
		_shoot_current_muzzle_index = (_shoot_current_muzzle_index + 1) % _shoot_muzzles.size()

		muzzles_to_shoot.append(muzzle)

	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	for muzzle in muzzles_to_shoot:
		var muzzle_pos: Vector3 = muzzle.global_position
		var target_pos: Vector3 = player.gun.camera.global_position - Vector3(0, 0.1, 0)

		if not properties.get("follow_y", false):
			target_pos.y = muzzle_pos.y

		var direction: Vector3 = (target_pos - muzzle_pos).normalized()

		bullet.set_deferred("global_position", muzzle_pos)
		bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
		bullet.fire.call_deferred(direction, properties.get("bullet_type", null))


func _on_player_bounce_area_entered(_body: Node) -> void:
	if _body is Player:
		_body.knockback_from(global_position, 10.0)


func is_player_nearby() -> bool:
	if not player:
		return false
	var distance: float = global_position.distance_to(player.global_position)
	return distance <= boss_type.detection_radius
