class_name BulletUpgrade
extends Upgrade


@export var bullet_type: BulletType


func _apply(_player: Player) -> void:
	var idx: int = BulletManager.types.find_custom(func(bt: BulletType) -> bool:
		return bt == bullet_type)
	BulletManager.types[idx].available = true
	PlayerManager.upgraded_bullet.emit(BulletManager.types[idx])


func _remove(_player: Player) -> void:
	var idx: int = BulletManager.types.find_custom(func(bt: BulletType) -> bool:
		return bt.name == bullet_type.name)
	BulletManager.types[idx].available = false


func _animation(player: Player) -> void:
	player.gun.set_bullet_type(bullet_type, true)
