class_name HealthPickup
extends Pickup


@export var heal_amount: float = 25.0
@export var overheal: bool = false


func _on_spawn(_node: PickupBase) -> void:
	pass


func _on_disable(node: PickupBase) -> void:
	node.pulse.start()
	node.collision.disabled = true


func _on_upgraded(_node: PickupBase, _upgrade: Upgrade) -> void:
	pass


func _on_recover(node: PickupBase) -> void:
	node.pulse.stop()
	node.collision.disabled = false


func _can_pickup(player: Player) -> bool:
	return player.health.current_health < player.health.max_health or overheal


func _apply(player: Player) -> bool:
	player.health.heal(heal_amount, overheal)
	return true
