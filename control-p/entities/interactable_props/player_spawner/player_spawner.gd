extends Node3D


@export var position_marker: Marker3D
@export var player_scene: PackedScene


func _ready() -> void:
	var parent: Node = get_parent()
	if not parent:
		push_error("PlayerSpawner must have a parent node.")
		return

	if parent is Node3D:
		var new_position: Vector3 = position_marker.global_position
		var player: Player = player_scene.instantiate()
		if PlayerManager.checkpoint and PlayerManager.checkpoint.position != Vector3.ZERO:
			player.position = parent.to_local(PlayerManager.checkpoint.position)
			player.rotation = PlayerManager.checkpoint.rotation
		else:
			player.position = parent.to_local(new_position)
			player.rotation = global_rotation
	
		parent.add_child.call_deferred(player)
