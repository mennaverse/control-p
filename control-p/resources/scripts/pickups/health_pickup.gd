class_name HealthPickup
extends Pickup


@export var heal_amount: float = 25.0
@export var overheal: bool = false


func _on_spawn(node: PickupBase) -> void:
	if node.has_already_been_picked_up():
		node.queue_free()


func _on_disable(_node: PickupBase) -> void:
	pass


func _on_upgraded(_node: PickupBase, _upgrade: Upgrade) -> void:
	pass


func _on_recover(_node: PickupBase) -> void:
	pass


func _get_sound() -> AudioReference:
	return AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.PICKUP,
		AudioPath.LIFE
	)


func _can_pickup(player: Player) -> bool:
	return player.health.current_health < player.health.max_health or overheal


func _apply(player: Player) -> bool:
	var amount: float = int(
		DifficultyManager.multiply(
			DifficultyManager.HEALTH_PICKUP_MULTIPLIER,
			heal_amount
		)
	)
	player.health.heal(amount, overheal)
	return true
