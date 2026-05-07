class_name BossFurnaceRunningState
extends BossState


@export var attack_damage: float = 15.0
@export var running_speed: float = 10.0
@export var wall_knockback_force: float = 10.0
@export var wall_collision_activation_delay: float = 0.15
@export var min_wall_collision_speed: float = 1.0
@export var camera_shake_duration: float = 0.3
@export var camera_shake_intensity: float = 0.25

var direction: Vector3 = Vector3.ZERO
var direction_set: bool = false
var _wall_collision_delay_left: float = 0.0


func _enter(enemy: BossBase) -> void:
	if enemy.animation_player.has_animation(&"running"):
		enemy.animation_player.play(&"running")

	_wall_collision_delay_left = wall_collision_activation_delay
	_register_wall_collisions(enemy)


func _physics_process(enemy: BossBase, _delta: float) -> void:
	if _wall_collision_delay_left > 0.0:
		_wall_collision_delay_left -= _delta

	if not direction_set:
		var furnace: EnemyBossFurnace = enemy as EnemyBossFurnace
		furnace.request_rotation_towards_player()
		direction_set = true
		if furnace.player:
			direction = furnace.player.global_position - furnace.global_position
			direction.y = 0
			direction = direction.normalized()
		else:
			direction = -enemy.transform.basis.z
			direction.y = 0
			direction = direction.normalized()
		await furnace.rotation_finished

	if direction_set:
		enemy.velocity = direction * running_speed
		enemy.move_and_slide()


func _exit(enemy: BossBase) -> void:
	direction_set = false
	direction = Vector3.ZERO
	if enemy.wall_collide_area:
		enemy.wall_collide_area.body_entered.disconnect(_on_wall_collide_body_entered.bind(enemy))


func _register_wall_collisions(enemy: EnemyBossFurnace) -> void:
	if enemy.wall_collide_area:
		enemy.wall_collide_area.body_entered.connect(_on_wall_collide_body_entered.bind(enemy))


func _on_wall_collide_body_entered(body: Node, enemy: EnemyBossFurnace) -> void:
	if body is Player:
		enemy.velocity = Vector3.ZERO
		body.knockback_from(enemy.global_position, 10.0)
		body.take_damage(attack_damage)
		enemy.change_state(&"idle")
		return

	if not direction_set:
		return

	if _wall_collision_delay_left > 0.0:
		return

	if enemy.velocity.length() < min_wall_collision_speed:
		return

	enemy.player.shake_camera(camera_shake_duration, camera_shake_intensity)
	enemy.velocity = Vector3.ZERO
	_knockback_from_wall(enemy)


func _knockback_from_wall(enemy: EnemyBossFurnace) -> void:
	enemy.velocity = -direction * wall_knockback_force
	enemy.change_state(&"disabled")
