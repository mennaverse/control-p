class_name Missile
extends Node3D


@export_category("Missile Properties")
@export var direct_damage: float = 20.0
@export var explosion_damage_multiplier: float = 0.8
@export var speed: float = 15.0
@export var turn_speed: float = 8.0

@export_category("References")
@export var model: Node3D
@export var animation_player: AnimationPlayer
@export var direct_area: Area3D
@export var explosion_area: Area3D
@export var explosion_decal: Decal

@export_category("Missile Behavior")
@export var parabolic: bool = false
@export var parabolic_amplitude: float = 2.0

var _target_position: Vector3 = Vector3.ZERO
var _time_elapsed: float = 0.0
var _direct_hit_player: bool = false
var _explode_audio: AudioReference


func _ready() -> void:
	rotation.x = deg_to_rad(90.0)
	direct_area.body_entered.connect(_on_direct_area_body_entered)
	explosion_area.body_entered.connect(_on_explosion_area_body_entered)
	animation_player.animation_finished.connect(_on_animation_finished)
	if animation_player.has_animation(&"explosion_decal"):
		animation_player.play(&"explosion_decal")

	explosion_area.monitoring = false
	_explode_audio = AudioReferences.get_audio(
		AudioPath.ENVIRONMENT,
		AudioPath.MISSILE,
		AudioPath.EXPLOSION
	)


func _process(delta: float) -> void:
	if parabolic:
		var height: float = 5.0 + sin(_time_elapsed * 2.0) * parabolic_amplitude
		var target_dir: Vector3 = global_position.direction_to(_target_position)
		var velocity: Vector3 = target_dir * speed
		velocity.y += height
		global_position += velocity * delta
		_time_elapsed = fmod(_time_elapsed, PI)

		if velocity.length_squared() > 0.0001:
			var target_forward: Vector3 = velocity.normalized()
			var target_basis: Basis = Basis.looking_at(target_forward)
			var current_quat: Quaternion = global_transform.basis.get_rotation_quaternion()
			var target_quat: Quaternion = target_basis.get_rotation_quaternion()

			var interpolated_quat: Quaternion = current_quat.slerp(target_quat, turn_speed * delta)
			global_transform.basis = Basis(interpolated_quat)
	else:
		var direction: Vector3 = global_position.direction_to(_target_position)
		global_position += direction * speed * delta
		look_at(global_position + direction)


func set_target_position(pos: Vector3) -> void:
	var state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var from: Vector3 = pos
	var to: Vector3 = pos - Vector3.UP * 10.0
	var exclude: Array = [direct_area.get_rid(), explosion_area.get_rid()]

	var parameters: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	parameters.exclude = exclude

	var result: Dictionary = state.intersect_ray(parameters)
	if result:
		_target_position = result.position
		explosion_decal.global_position = result.position
	else:
		_target_position = pos
		explosion_decal.global_position = pos


func _disappear() -> void:
	set_process(false)
	model.hide()


func _free() -> void:
	queue_free()


func _explode() -> void:
	AudioManager.play_audio_3d(_explode_audio, global_position)
	if animation_player.has_animation(&"explosion"):
		_disappear()
		explosion_area.monitoring = not _direct_hit_player
		animation_player.play(&"explosion")
	else:
		_disappear()
		explosion_area.monitoring = not _direct_hit_player
		_free()


func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "explosion":
		_free()


func _on_direct_area_body_entered(body: Node3D) -> void:
	if body is Node3D:
		var enemy_base: BossBase = body.find_child("BossBase") as BossBase
		if enemy_base:
			return

	if body is Player:
		body.take_damage(direct_damage)
		body.knockback_from(global_position, 15.0)
		_direct_hit_player = true
		_explode()
		return

	_explode()


func _on_explosion_area_body_entered(body: Node3D) -> void:
	if body is Player:
		body.take_damage(direct_damage * explosion_damage_multiplier)
		body.knockback_from(global_position, 10.0)
