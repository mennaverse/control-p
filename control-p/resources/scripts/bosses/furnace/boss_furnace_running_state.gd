class_name BossFurnaceRunningState
extends BossState


@export var running_speed: float = 5.0
@export var wall_knockback_force: float = 10.0

var direction_set: bool = false


func _enter(enemy: BossBase) -> void:
	if enemy.animation_player.has_animation(&"running"):
		enemy.animation_player.play(&"running")

	_register_wall_collisions(enemy)


func _physics_process(enemy: BossBase, _delta: float) -> void:
	if not direction_set:
		_update_direction_towards_player(enemy)

	var velocity: Vector3 = Vector3.FORWARD * enemy.basis * running_speed
	enemy.velocity = velocity
	enemy.move_and_slide()


func _exit(enemy: BossBase) -> void:
	direction_set = false
	if enemy.wall_collide_area:
		enemy.wall_collide_area.body_entered.disconnect(_on_wall_collide_body_entered.bind(enemy))


func _register_wall_collisions(enemy: EnemyBossFurnace) -> void:
	if enemy.wall_collide_area:
		enemy.wall_collide_area.body_entered.connect(_on_wall_collide_body_entered.bind(enemy))


func _on_wall_collide_body_entered(body: Node, enemy: EnemyBossFurnace) -> void:
	if body is Player:
		body.knockback_from(enemy.global_position, 10.0)
		return

	_knockback_from_wall(enemy)


func _update_direction_towards_player(boss: EnemyBossFurnace) -> void:
	var player: Player = boss.player

	var direction: Vector3 = (player.global_position - boss.global_position).normalized()
	direction.y = 0

	var angle: float = atan2(direction.x, direction.z)
	boss.rotation.y = angle
	direction_set = true


func _knockback_from_wall(enemy: EnemyBossFurnace) -> void:
	var direction: Vector3 = -enemy.transform.basis.z.normalized()
	direction.y = 0
	enemy.velocity = direction * wall_knockback_force
	enemy.change_state(&"disabled")
