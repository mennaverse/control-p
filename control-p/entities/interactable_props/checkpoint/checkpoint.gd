class_name Checkpoint
extends Node3D


@export var target_name: String = ""


func _activate(_activator: Activator = null) -> void:
	PlayerManager.checkpoint_reached.emit(self)


func to_dict() -> Dictionary:
	return {
		"target_name": target_name,
		"position": position,
		"rotation": rotation,
		"bullet_types_ammo": BulletManager.get_bullet_types_ammo().duplicate_deep(),
		"keys_collected": PlayerManager.keys_collected.duplicate(),
		"upgrades_unlocked": PlayerManager.upgrades.keys().map(func(upgrade: Upgrade) -> StringName:
			return upgrade.name),
		"enemy_groups_defeated": PlayerManager.enemy_groups_defeated.duplicate_deep(),
		"triggered_events": PlayerManager.triggered_events.duplicate_deep()
	}
