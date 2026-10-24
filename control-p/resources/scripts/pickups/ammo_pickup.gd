class_name AmmoPickup
extends Pickup


@export var bullet_type: BulletType
@export var amount: int = 25


func _on_spawn(node: PickupBase) -> void:
	_update_visibility_from_player(node)


func _on_disable(node: PickupBase) -> void:
	node.pulse.start()
	node.collision.disabled = true
	_update_visibility(node, false)


func _on_recover(node: PickupBase) -> void:
	node.pulse.stop()
	node.collision.disabled = false
	_update_visibility(node, true)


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

	_player.game_ui.set_ammo(bullet_type, bullet_type.remaining_ammo)
	_player.game_ui.acquire_ammo(bullet_type, amount)
	
	return true


func _get_sound() -> AudioReference:
	return AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.PICKUP,
		AudioPath.AMMO,
		AudioPath.NORMAL
	)


func _on_upgraded(node: PickupBase, upgrade: Upgrade) -> void:
	if upgrade is not BulletUpgrade:
		return
	
	if upgrade.bullet_type != bullet_type:
		return
	
	_update_visibility(node)


func _update_visibility_from_player(node: PickupBase) -> void:
	var has: bool = BulletManager.has_bullet_type(bullet_type)
	_update_visibility(node, has)


func _update_visibility(node: PickupBase, enabled: bool = true) -> void:
	node.collision.disabled = not enabled
	
	if enabled:
		node.pulse.stop()
		return
	
	var has: bool = BulletManager.has_bullet_type(bullet_type)
	if not has:
		node.transparency.disable()
		return
	node.pulse.start()
