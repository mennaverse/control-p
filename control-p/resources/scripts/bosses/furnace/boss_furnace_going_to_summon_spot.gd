class_name BossFurnaceGoingToSummonSpotState
extends BossState


@export var attack_damage: float = 15.0
@export var running_speed: float = 8.0

var direction: Vector3 = Vector3.ZERO
var direction_set: bool = false


func _enter(_enemy: BossBase) -> void:
	var enemy: EnemyBossFurnace = _enemy as EnemyBossFurnace
	enemy.nav_agent.target_position = enemy.spawn_position

	if enemy.animation_player.has_animation(&"running"):
		enemy.animation_player.play(&"running")

	_register_wall_collisions(enemy)


func _physics_process(enemy: BossBase, _delta: float) -> void:
	var next_position: Vector3 = enemy.nav_agent.get_next_path_position()

	if enemy.global_position.distance_to(next_position) < 0.5:
		enemy.change_state(&"summoning")
		return

	if not direction_set:
		var furnace: EnemyBossFurnace = enemy as EnemyBossFurnace
		furnace.request_rotation_towards_position(furnace.position)
		direction_set = true
		direction = furnace.global_position.direction_to(next_position)
		direction.y = 0
		direction = direction.normalized()
		await furnace.rotation_finished

	if direction_set:
		enemy.velocity = direction * running_speed
		enemy.move_and_slide()


func _exit(enemy: BossBase) -> void:
	enemy.velocity = Vector3.ZERO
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