@tool
class_name EnemyBossFurnace
extends BossBase


signal rotation_finished()

@export_category("Properties")
@export var gravity: float = 10.0

@export_category("References")
@export var missile_muzzle: Marker3D
@export var shooting_muzzle: Marker3D
@export var wall_collide_area: Area3D
@export var player_bouncing_areas: Array[Area3D] = []

var _rotation_requested: float = 0.0
var _is_rotation_requested: bool = false


func _ready() -> void:
	super._ready()

	if animation_player.has_animation(&"dead"):
		animation_player.play(&"dead")

	for area in player_bouncing_areas:
		area.body_entered.connect(_on_player_bounce_area_entered)


func _process(_delta: float) -> void:
	super._process(_delta)

	if _is_rotation_requested:
		rotation.y = lerp_angle(rotation.y, _rotation_requested, 0.5)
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

	shake()

	bullet.confirm_hit()


func request_rotation_towards_position(target_position: Vector3) -> void:
	var direction: Vector3 = (target_position - global_position).normalized()
	direction.y = 0

	_rotation_requested = atan2(direction.x, direction.z)
	_is_rotation_requested = true


func request_rotation_towards_player() -> void:
	if not player:
		return

	var direction: Vector3 = (player.global_position - global_position).normalized()
	direction.y = 0

	_rotation_requested = atan2(direction.x, direction.z)
	_is_rotation_requested = true


func _shoot_at_player(type: EnemyBulletType) -> void:
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var muzzle_pos: Vector3 = shooting_muzzle.global_position
	var target_pos: Vector3 = player.gun.camera.global_position - Vector3(0, 0.1, 0)

	if target_pos.y > muzzle_pos.y:
		target_pos.y = muzzle_pos.y

	var direction: Vector3 = muzzle_pos.direction_to(target_pos)

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func _shoot_forward(type: EnemyBulletType) -> void:
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var player_pos: Vector3 = player.gun.camera.global_position - Vector3(0, 0.1, 0)
	var player_dir: Vector3 = shooting_muzzle.global_position.direction_to(player_pos)

	var direction: Vector3 = -shooting_muzzle.global_transform.basis.z.normalized()
	if direction.y > player_dir.y:
		direction.y = player_dir.y

	var muzzle_pos: Vector3 = shooting_muzzle.global_position

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func _on_player_bounce_area_entered(_body: Node) -> void:
	if _body is Player:
		_body.knockback_from(global_position, 10.0)
		_body.take_damage(10.0)


func is_player_nearby() -> bool:
	if not player:
		return false
	var distance: float = global_position.distance_to(player.global_position)
	return distance <= boss_type.detection_radius
