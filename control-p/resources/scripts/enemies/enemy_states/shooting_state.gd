class_name ShootingState
extends EnemyState


@export var bullet_scene: PackedScene
@export var fire_all_at_once: bool = false
@export var follow_y: bool = false
@export var fire_rate: float = 1.0
@export var bullet_speed: float = 20.0
@export var bullet_lifetime: float = 5.0

var player: Player
var fire_timer: float = 0.0
var muzzle_container: Node3D
var muzzles: Array[Node3D] = []
var current_muzzle_index: int = 0


func _enter(enemy: EnemyBase) -> void:
	if not player:
		player = enemy.player

	if not muzzle_container and enemy.shooting_muzzles:
		muzzle_container = enemy.shooting_muzzles
		for muzzle in muzzle_container.get_children():
			if muzzle is Node3D:
				muzzles.append(muzzle)


func _process(enemy: EnemyBase, delta: float) -> void:
	if not player:
		return
	
	print("player found")
	var target_pos: Vector3 = player.global_position
	if not follow_y:
		target_pos.y = enemy.global_position.y
	muzzle_container.look_at(target_pos)

	fire_timer += delta
	if fire_timer >= fire_rate:
		fire_timer = 0.0
		if _is_player_nearby(enemy):
			shoot(enemy)
		else:
			enemy.change_state(IdleState)


func shoot(_enemy: EnemyBase) -> void:
	if not bullet_scene or muzzles.is_empty():
		return
	
	if fire_all_at_once:
		for muzzle in muzzles:
			var bullet: EnemyBullet = EnemyBulletManager.get_bullet()
			bullet.global_transform = muzzle.global_transform
	else:
		var spawn_point: Node3D = muzzles[current_muzzle_index]
		var bullet: EnemyBullet = EnemyBulletManager.get_bullet()
		bullet.global_transform = spawn_point.global_transform

		current_muzzle_index = (current_muzzle_index + 1) % muzzles.size()


func _is_player_nearby(enemy: EnemyBase) -> bool:
	if not player:
		return false
	
	var distance: float = enemy.global_position.distance_to(player.global_position)
	return distance <= enemy.enemy_type.detection_radius
