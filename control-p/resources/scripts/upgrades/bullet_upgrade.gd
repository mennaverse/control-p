class_name BulletUpgrade
extends Upgrade


@export var bullet_type: BulletType


func _apply(_player: Player) -> void:
	PlayerManager.unlock_upgrade(self)


func _remove(_player: Player) -> void:
	PlayerManager.lock_upgrade(self)


func _animation(player: Player) -> void:
	player.gun.set_bullet_type(bullet_type, true)
