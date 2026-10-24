@tool
class_name EnemyBossFurnace
extends CharacterBody3D


signal rotation_finished


@export_category("Properties")
@export var gravity: float = 10.0
@export var avoidance_radius: float = 2.0
@export var damage_rules: Array[BulletDamageRule] = []


@export_category("References")
@export var base: BossBase
@export var animation_player: AnimationPlayer
@export var nav_agent: NavigationAgent3D
@export var missile_muzzle: Marker3D
@export var shooting_muzzle: Marker3D
@export var wall_collide_area: Area3D
@export var explosion_player: ExplosionPlayer
@export var player_bouncing_areas: Array[Area3D] = []
@export var colliders: Array[CollisionShape3D] = []
@export var weak_point_areas: Array[WeakPointArea] = []
@export var vulnerable_particles: Array[GPUParticles3D] = []

var _rotation_requested: float = 0.0
var _is_rotation_requested: bool = false
var spawn_position: Vector3 = Vector3.ZERO


func _func_godot_apply_properties(properties: Dictionary) -> void:
	get_parent().set_editable_instance(self, true)
	base._func_godot_apply_properties(properties)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	base.disabled.connect(_on_base_disabled)

	spawn_position = position

	if animation_player.has_animation(&"dead"):
		animation_player.play(&"dead")

	for area in player_bouncing_areas:
		area.body_entered.connect(_on_player_bounce_area_entered)

	var obstacle_rid: RID = NavigationServer3D.obstacle_create()
	var default_map_rid: RID = NavigationServer3D.agent_get_map(nav_agent.get_rid())

	NavigationServer3D.obstacle_set_map(obstacle_rid, default_map_rid)
	NavigationServer3D.obstacle_set_position(obstacle_rid, global_position)
	NavigationServer3D.obstacle_set_radius(obstacle_rid, avoidance_radius)

	NavigationServer3D.obstacle_set_avoidance_enabled(obstacle_rid, true)


func _process(_delta: float) -> void:
	if _is_rotation_requested:
		rotation.y = lerp_angle(rotation.y, _rotation_requested, 0.5)
		if absf(rotation.y - _rotation_requested) < 0.01:
			rotation.y = _rotation_requested
			_is_rotation_requested = false
			rotation_finished.emit()


func _physics_process(_delta: float) -> void:
	if not base.enabled:
		return
	
	if not is_on_floor():
		velocity.y -= gravity


func request_rotation_towards_position(target_position: Vector3) -> void:
	var direction: Vector3 = (target_position - global_position).normalized()
	direction.y = 0

	_rotation_requested = atan2(direction.x, direction.z)
	_is_rotation_requested = true


func request_rotation_towards_player() -> void:
	if not base.player:
		return

	var direction: Vector3 = (base.player.global_position - global_position).normalized()
	direction.y = 0

	_rotation_requested = atan2(direction.x, direction.z)
	_is_rotation_requested = true


func set_vulnerability_particles(active: bool) -> void:
	for particles in vulnerable_particles:
		if active:
			particles.emitting = true
		else:
			particles.emitting = false


func set_vulnerable(vulnerable: bool) -> void:
	for area in weak_point_areas:
		area.vulnerable = vulnerable


func _on_base_disabled() -> void:
	disable_collisions()


func disable_collisions() -> void:
	for collider in colliders:
		collider.disabled = true


func _shoot_at_player(type: EnemyBulletType) -> void:
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var muzzle_pos: Vector3 = shooting_muzzle.global_position
	var target_pos: Vector3 = base.player.gun.camera.global_position - Vector3(0, 0.1, 0)

	if target_pos.y > muzzle_pos.y:
		target_pos.y = muzzle_pos.y

	var direction: Vector3 = muzzle_pos.direction_to(target_pos)

	var shooting_audio: AudioReference = AudioReferences.get_audio_by_path(type.shooting_audio)

	if shooting_audio:
		AudioManager.play_audio_3d(
				shooting_audio,
				global_position
		)

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func _shoot_forward(type: EnemyBulletType) -> void:
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var player_pos: Vector3 = base.player.gun.camera.global_position - Vector3(0, 0.1, 0)
	var player_dir: Vector3 = shooting_muzzle.global_position.direction_to(player_pos)

	var direction: Vector3 = -shooting_muzzle.global_transform.basis.z.normalized()
	if direction.y > player_dir.y:
		direction.y = player_dir.y

	var muzzle_pos: Vector3 = shooting_muzzle.global_position

	var shooting_audio: AudioReference = AudioReferences.get_audio_by_path(type.shooting_audio)

	if shooting_audio:
		AudioManager.play_audio_3d(
				shooting_audio,
				global_position
		)

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func _on_player_bounce_area_entered(body: Node) -> void:
	if body is Player:
		body.knockback_from(global_position, 10.0)
		body.take_damage(10.0)
