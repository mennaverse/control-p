class_name BossFurnaceGoingToSummonSpotState
extends BossStateNode


@export var attack_damage: float = 15.0
@export var running_speed: float = 8.0

var direction: Vector3 = Vector3.ZERO
var direction_set: bool = false
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	obj.nav_agent.target_position = obj.spawn_position
	if obj.animation_player.has_animation(&"running"):
		obj.animation_player.play(&"running")
	_register_wall_collisions()


func _exit_state() -> void:
	obj.velocity = Vector3.ZERO
	direction_set = false
	direction = Vector3.ZERO
	if obj.wall_collide_area:
		obj.wall_collide_area.body_entered.disconnect(_on_wall_collide_body_entered)


func _state_physics_process(_delta: float) -> void:
	var next_position: Vector3 = obj.nav_agent.get_next_path_position()
	if obj.global_position.distance_to(next_position) < 0.5:
		boss.change_state(&"summoning")
		return
	if not direction_set:
		obj.request_rotation_towards_position(next_position)
		direction_set = true
		direction = obj.global_position.direction_to(next_position)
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
		body.knockback_from(obj.global_position, 10.0)
		body.take_damage(attack_damage)
		boss.change_state(&"idle")
