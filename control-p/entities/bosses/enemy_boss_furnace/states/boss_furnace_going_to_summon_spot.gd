class_name BossFurnaceGoingToSummonSpotState
extends BossStateNode


@export var attack_damage: float = 15.0
@export var running_speed: float = 8.0

var direction: Vector3 = Vector3.ZERO
var direction_set: bool = false


func _enter_state() -> void:
	boss.nav_agent.target_position = boss.spawn_position
	if boss.animation_player.has_animation(&"running"):
		boss.animation_player.play(&"running")
	_register_wall_collisions()


func _exit_state() -> void:
	boss.velocity = Vector3.ZERO
	direction_set = false
	direction = Vector3.ZERO
	if boss.wall_collide_area:
		boss.wall_collide_area.body_entered.disconnect(_on_wall_collide_body_entered)


func _state_physics_process(_delta: float) -> void:
	var next_position: Vector3 = boss.nav_agent.get_next_path_position()
	if boss.global_position.distance_to(next_position) < 0.5:
		boss.change_state(&"summoning")
		return
	if not direction_set:
		boss.request_rotation_towards_position(next_position)
		direction_set = true
		direction = boss.global_position.direction_to(next_position)
		direction.y = 0
		direction = direction.normalized()
		await boss.rotation_finished
	if direction_set:
		boss.velocity = direction * running_speed
		boss.move_and_slide()


func _register_wall_collisions() -> void:
	if boss.wall_collide_area:
		boss.wall_collide_area.body_entered.connect(_on_wall_collide_body_entered)


func _on_wall_collide_body_entered(body: Node) -> void:
	if body is Player:
		boss.velocity = Vector3.ZERO
		body.knockback_from(boss.global_position, 10.0)
		body.take_damage(attack_damage)
		boss.change_state(&"idle")
