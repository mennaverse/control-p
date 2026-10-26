class_name BossFurnaceRunningState
extends BossStateNode


@export var attack_damage: float = 15.0
@export var running_speed: float = 25.0
@export var wall_knockback_force: float = 10.0
@export var wall_collision_activation_delay: float = 0.15
@export var min_wall_collision_speed: float = 0.0
@export var camera_shake_duration: float = 0.3
@export var camera_shake_intensity: float = 0.25

var direction: Vector3 = Vector3.ZERO
var direction_set: bool = false
var _wall_collision_delay_left: float = 0.0
var obj: EnemyBossFurnace
var knockback_audio: AudioReference
var player_hit_audio: AudioReference


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace
	knockback_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.FURNACE,
		AudioPath.WALL_SLAM
	)
	player_hit_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.FURNACE,
		AudioPath.PLAYER_HIT
	)


func _enter_state() -> void:
	if obj.animation_player.has_animation(&"running"):
		obj.animation_player.play(&"running")
	_wall_collision_delay_left = wall_collision_activation_delay
	_register_wall_collisions()


func _exit_state() -> void:
	direction_set = false
	direction = Vector3.ZERO
	if obj.wall_collide_area:
		obj.wall_collide_area.body_entered.disconnect(_on_wall_collide_body_entered)


func _state_physics_process(delta: float) -> void:
	if _wall_collision_delay_left > 0.0:
		_wall_collision_delay_left -= delta
	if not direction_set:
		obj.request_rotation_towards_player()
		direction_set = true
		if boss.player:
			direction = boss.player.global_position - obj.global_position
			direction.y = 0
			direction = direction.normalized()
		else:
			direction = -boss.transform.basis.z
			direction.y = 0
			direction = direction.normalized()
	if direction_set:
		obj.velocity = direction * running_speed
		obj.move_and_slide()


func _register_wall_collisions() -> void:
	if obj.wall_collide_area:
		obj.wall_collide_area.body_entered.connect(_on_wall_collide_body_entered)


func _on_wall_collide_body_entered(body: Node) -> void:
	if body is Player:
		obj.velocity = Vector3.ZERO
		AudioManager.play_audio_3d(player_hit_audio, obj.global_position)
		body.knockback_from(obj.global_position, 10.0)
		body.take_damage(attack_damage)
		boss.change_state(&"idle")
		return

	if not direction_set:
		return

	if _wall_collision_delay_left > 0.0:
		return

	if obj.velocity.length() < min_wall_collision_speed:
		return

	boss.player.shake_camera(camera_shake_duration, camera_shake_intensity)
	obj.velocity = Vector3.ZERO
	AudioManager.play_audio_3d(knockback_audio, obj.global_position)
	_knockback_from_wall()


func _knockback_from_wall() -> void:
	obj.velocity = -direction * wall_knockback_force
	boss.change_state(&"disabled")
