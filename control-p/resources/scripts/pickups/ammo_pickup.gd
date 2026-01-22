class_name AmmoPickup
extends Pickup


@export var bullet_type: BulletType
@export var amount: int = 25


func _can_pickup(_player: Player) -> bool:
	return BulletManager.can_pickup_ammo(bullet_type)


func _apply(_player: Player) -> bool:
	if not BulletManager.can_pickup_ammo(bullet_type):
		return false
	
	bullet_type.remaining_ammo += amount
	bullet_type.remaining_ammo = mini(
			bullet_type.remaining_ammo,
			bullet_type.max_ammo_amount
	)
	
	return true
