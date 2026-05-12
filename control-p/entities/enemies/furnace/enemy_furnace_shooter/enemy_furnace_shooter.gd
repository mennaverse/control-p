@tool
class_name EnemyFurnaceShooter
extends EnemyBase


@export_category("Properties")
@export var gravity: float = 10.0

@export_category("References")
@export var shooting_muzzles: Array[Marker3D] = []


func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	
	if not is_on_floor():
		velocity.y -= gravity

	move_and_slide()


func shoot(type: EnemyBulletType) -> void:
	for muzzle in shooting_muzzles:
		var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

		var muzzle_pos: Vector3 = muzzle.global_position
		var target_pos: Vector3 = player.gun.camera.global_position - Vector3(0, 0.1, 0)

		if target_pos.y > muzzle_pos.y:
			target_pos.y = muzzle_pos.y

		var direction: Vector3 = (target_pos - muzzle_pos).normalized()

		bullet.set_deferred("global_position", muzzle_pos)
		bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
		bullet.fire.call_deferred(direction, type)
