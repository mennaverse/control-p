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
		var player: CharacterBody3D = player_scene.instantiate()
		player.position = parent.to_local(new_position)
		player.rotation = global_rotation
	
		parent.add_child.call_deferred(player)
