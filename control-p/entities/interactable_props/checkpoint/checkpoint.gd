class_name Checkpoint
extends Node3D


@export var target_name: String = ""
@export var pivot: Marker3D


func _activate(_activator: Activator = null) -> void:
	if not PlayerManager.checkpoint or PlayerManager.checkpoint.checkpoint_name != target_name:
		PlayerManager.checkpoint_reached.emit(self)


func to_dict() -> Dictionary:
	var player: Player = get_tree().get_first_node_in_group("player")
	return {
		"scene_path": LevelManager.scene_path,
		"checkpoint_name": target_name,
		"position": pivot.global_position,
		"rotation": pivot.global_rotation,
		"health": player.health.current_health,
		"bullet_types_ammo": BulletManager.get_bullet_types_ammo().duplicate_deep(),
		"keys_collected": PlayerManager.keys_collected.duplicate(),
		"upgrades": PlayerManager.upgrades.map(func(upgrade: Upgrade) -> StringName:
			return upgrade.name),
		"enemy_groups_defeated": PlayerManager.enemy_groups_defeated.duplicate_deep(),
		"triggered_events": PlayerManager.triggered_events.duplicate_deep()
	}
