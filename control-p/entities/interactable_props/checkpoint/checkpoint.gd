@tool
class_name Checkpoint
extends Node3D


@export var checkpoint_name: String = "checkpoint"
@export var receivers: String = ""
@export var receivers_array: Array[String] = []
@export var pivot: Marker3D


static func to_dict(node: Node, _checkpoint_name: String, _pos: Vector3, _rot: Vector3) -> Dictionary:
	var player: Player = node.get_tree().get_first_node_in_group("player")

	return {
		"scene_id": LevelManager.scene_id,
		"checkpoint_name": _checkpoint_name,
		"position": _pos,
		"rotation": _rot,
		"health": player.health.current_health,
		"bullet_types_ammo": BulletManager.get_bullet_types_ammo().duplicate_deep(),
		"upgrades": PlayerManager.upgrades.map(func(upgrade: Upgrade) -> StringName:
			return upgrade.name),
		"enemy_groups_defeated": PlayerManager.enemy_groups_defeated.duplicate_deep(),
		"triggered_events": PlayerManager.triggered_events.duplicate_deep(),
		"states": PlayerManager.states.duplicate_deep()
	}



func _func_godot_apply_properties(properties: Dictionary) -> void:
	receivers_array = []
	receivers_array.append_array(properties.get("receivers", "").split(" ", false))


func _activate(_activator: Activator = null) -> void:
	for receiver in receivers_array:
		if PlayerManager.triggered_events.has(receiver):
			return

	if not PlayerManager.checkpoint or PlayerManager.checkpoint.checkpoint_name != checkpoint_name:
		PlayerManager.checkpoint_reached.emit(self)


func instance_to_dict() -> Dictionary:
	return Checkpoint.to_dict(self, checkpoint_name, pivot.global_position, pivot.global_rotation)
