class_name AmmoPickup
extends Pickup


@export var bullet_type: BulletType
@export var amount: int = 25


func _on_spawn(node: PickupBase) -> void:
	var callable: Callable = _on_upgraded.bind(node)
	if not PlayerManager.upgraded_bullet.is_connected(callable):
		PlayerManager.upgraded_bullet.connect(callable)
	_update_visibility(node)


func _on_disable(node: PickupBase) -> void:
	node.pulse.start()
	node.collision.disabled = true


func _on_recover(node: PickupBase) -> void:
	node.pulse.stop()
	node.collision.disabled = false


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


func _on_upgraded(type: BulletType, node: PickupBase) -> void:
	if type != bullet_type:
		return
	
	_update_visibility(node)


func _update_visibility(node: PickupBase) -> void:
	var has: bool = BulletManager.has_bullet_type(bullet_type)
	
	node.collision.disabled = not has
	
	if has:
		node.pulse.stop()
	else:
		node.pulse.start()
