@tool
class_name Checkpoint
extends Node3D


@export var checkpoint_name: String = "checkpoint"
@export var receivers: String = ""
@export var receivers_array: Array[String] = []
@export var pivot: Marker3D


func _func_godot_apply_properties(properties: Dictionary) -> void:
	receivers_array = []
	receivers_array.append_array(properties.get("receivers", "").split(" ", false))


func _activate(_activator: Activator = null) -> void:
	for receiver in receivers_array:
		if not PlayerManager.triggered_events.has(receiver):
			return

	if not PlayerManager.checkpoint or PlayerManager.checkpoint.checkpoint_name != checkpoint_name:
		PlayerManager.checkpoint_reached.emit(self)


func to_dict() -> Dictionary:
	var player: Player = get_tree().get_first_node_in_group("player")

	return {
		"scene_id": LevelManager.scene_id,
		"checkpoint_name": checkpoint_name,
		"position": pivot.global_position,
		"rotation": pivot.global_rotation,
		"health": player.health.current_health,
		"bullet_types_ammo": BulletManager.get_bullet_types_ammo().duplicate_deep(),
		"upgrades": PlayerManager.upgrades.map(func(upgrade: Upgrade) -> StringName:
			return upgrade.name),
		"enemy_groups_defeated": PlayerManager.enemy_groups_defeated.duplicate_deep(),
		"triggered_events": PlayerManager.triggered_events.duplicate_deep()
	}
