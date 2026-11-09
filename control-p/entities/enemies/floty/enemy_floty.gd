@tool
class_name EnemyFloty
extends CharacterBody3D


const PARRIED_DAMAGE: float = 10.0
const UNBLOCK_IS_DODGING_KEY: StringName = &"unblock_is_dodging"
const UNBLOCK_DIRECTION_KEY: StringName = &"unblock_direction"
const UNBLOCK_ORBIT_SIDE_KEY: StringName = &"unblock_orbit_side"


@export_category("Properties")
@export var close_range_distance: float = 8.0
@export var range_distance: float = 25.0
@export var knockback_force: float = 8.0
@export var touch_damage: float = 5.0
@export var tilt_multiplier: float = 1.5
@export var max_move_pitch: float = deg_to_rad(8.0)
@export var max_move_roll: float = deg_to_rad(12.0)
@export var tilt_response: float = 10.0

@export_category("References")
@export var shooting_muzzle: Marker3D
@export var bullet_dodge_area: Area3D
@export var base: EnemyBase
@export var animation_player: AnimationPlayer
@export var knockback_player_area: Area3D
@export var flash_component: FlashComponent
@export var shake_component: ShakeComponent
@export var die_particle: DieParticle
@export var status_effect: StatusEffectComponent

var _hit_sound: AudioReference
var _need_to_rotate: bool = false
var _return_rotation: bool = false
var _follow_velocity: bool = false
var _target_rot_x: float = 0.0
var _target_rot_y: float = 0.0
var _target_rot_z: float = 0.0


func _func_godot_apply_properties(properties: Dictionary) -> void:
	properties.set("only_model", true)
	FuncGodotUtils.apply_properties(properties, base)


func _func_godot_build_complete() -> void:
	FuncGodotUtils.build_complete(get_parent(), base)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	bullet_dodge_area.body_entered.connect(_on_bullet_dodge_area_body_entered)
	bullet_dodge_area.area_entered.connect(_on_bullet_dodge_area_body_entered)
	knockback_player_area.body_entered.connect(_on_knockback_player_area_body_entered)
	base.health.died.connect(_on_health_died)
	base.health.took_damage.connect(_on_health_took_damage)
	_hit_sound = AudioReferences.get_audio(
		AudioPath.ENEMY,
		AudioPath.HIT
	)


func _process(_delta: float) -> void:
	if _need_to_rotate or _follow_velocity:
		if _follow_velocity:
			tilt_towards_velocity()
		base.model.rotation.x = lerp_angle(base.model.rotation.x, _target_rot_x, 0.2)
		base.model.rotation.y = lerp_angle(base.model.rotation.y, _target_rot_y, 0.2)
		base.model.rotation.z = lerp_angle(base.model.rotation.z, _target_rot_z, 0.2)
		if (
				_need_to_rotate
				and absf(angle_difference(base.model.rotation.x, _target_rot_x)) < 0.01
				and absf(angle_difference(base.model.rotation.y, _target_rot_y)) < 0.01
				and absf(angle_difference(base.model.rotation.z, _target_rot_z)) < 0.01
		):
			if _return_rotation:
				_target_rot_x = 0.0
				_return_rotation = false
			else:
				_need_to_rotate = false
				_return_rotation = false


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	base.health.take_damage(PARRIED_DAMAGE * bullet.reflected_damage_multiplier)

	if flash_component:
		flash_component.flash()
	bullet.confirm_hit()


func shot(bullet: Bullet) -> bool:
	var damage_amount: float = 0.0
	for rule in base.damage_rules:
		if not rule.bullet_type or rule.bullet_type == bullet.current_type:
			damage_amount += rule.calculate_damage()

	if status_effect and bullet.current_type in PlayerManager.status_effects.keys():
		var type: StatusEffectType = PlayerManager.status_effects[bullet.current_type]
		status_effect.apply(type.name)

	base.health.take_damage(damage_amount, {"bullet": bullet})

	return true


func shoot(type: EnemyBulletType) -> void:
	var muzzle: Marker3D = shooting_muzzle
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var muzzle_pos: Vector3 = muzzle.global_position
	var target_pos: Vector3 = base.player.gun.camera.global_position - Vector3(0, 0.1, 0)

	var direction: Vector3 = (target_pos - muzzle_pos).normalized()
	var shooting_audio: AudioReference = AudioReferences.get_audio_by_path(type.shooting_audio)

	if shooting_audio:
		AudioManager.play_audio_3d(
				shooting_audio,
				global_position
		)

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func is_player_in_range() -> bool:
	var player: Player = base.player
	return global_position.distance_to(player.global_position) <= range_distance


func is_player_in_sight() -> bool:
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var player: Player = base.player
	if not player:
		return false

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		base.model.global_position,
		player.global_position,
		Consts.PLAYER_LAYER | Consts.GENERAL_LAYER | Consts.NAVIGATION_IGNORE_LAYER,
		[self, knockback_player_area, bullet_dodge_area]
	)

	var result: Dictionary = space_state.intersect_ray(query)

	return result.is_empty() or (not result.is_empty() and result["collider"] is Player)


func rotate_towards_player(with_pitch: bool = false, return_rotation: bool = false) -> void:
	if not base.player:
		base._try_acquire_player()
		if not base.player:
			return
	var player: Player = base.player
	var direction: Vector3 = global_position.direction_to(player.global_position)
	var horizontal_distance: float = Vector2(direction.x, direction.z).length()
	var target_rotation: Vector3 = Vector3(
		-atan2(direction.y, horizontal_distance),
		atan2(direction.x, direction.z),
		0
	)
	if with_pitch:
		_target_rot_x = target_rotation.x
	else:
		_target_rot_x = 0.0
	_target_rot_y = target_rotation.y
	_target_rot_z = 0.0
	_need_to_rotate = true
	_return_rotation = return_rotation


func tilt_towards_velocity() -> void:
	var vel: Vector3 = velocity.rotated(
		Vector3.UP,
		-base.model.global_rotation.y
	)

	var target_pitch: float = vel.z * tilt_multiplier
	var target_roll: float = -vel.x * tilt_multiplier

	_target_rot_x = clampf(target_pitch, -max_move_pitch, max_move_pitch)
	_target_rot_z = clampf(target_roll, -max_move_roll, max_move_roll)


func start_follow_velocity() -> void:
	_follow_velocity = true


func stop_follow_velocity() -> void:
	_follow_velocity = false


func _on_knockback_player_area_body_entered(body: Node) -> void:
	if body is Player:
		body.knockback_from(position, knockback_force)

		body.take_damage(
			int(
				DifficultyManager.multiply(
					DifficultyManager.ENEMY_TOUCH_DAMAGE,
					touch_damage
				)
			)
		)


func _on_health_died() -> void:
	if die_particle:
		die_particle.reparent(_get_die_particle_parent())
		die_particle.play()
	base.die()
	queue_free()


func _get_die_particle_parent() -> Node:
	var parent: Node = get_parent()
	if parent is EnemyGroup and parent.get_parent():
		return parent.get_parent()
	return parent


func _on_health_took_damage(amount: float, meta: Dictionary) -> void:
	if flash_component:
		flash_component.flash()

	if shake_component:
		shake_component.shake()

	if meta.has("bullet"):
		var bullet: Bullet = meta["bullet"]
		base.show_damage_label(bullet.global_position, amount)
	else:
		base.show_damage_label(global_position, amount)

	AudioManager.play_audio_3d(_hit_sound, global_position)


func _on_bullet_dodge_area_body_entered(body: Node3D) -> void:
	var parent: Node = body.get_parent()
	if parent is Bullet:
		var bullet: Bullet = parent
		var shot_right: Vector3 = bullet.global_basis.x
		var enemy_offset: Vector3 = global_position - bullet.global_position
		var side: float = enemy_offset.dot(shot_right)

		var dodge_direction: Vector3 = shot_right if side > 0.0 else -shot_right

		base.blackboard.set(UNBLOCK_DIRECTION_KEY, dodge_direction)
		base.blackboard.set(UNBLOCK_IS_DODGING_KEY, true)
		base.state_machine.change_state(&"unblock_path")
