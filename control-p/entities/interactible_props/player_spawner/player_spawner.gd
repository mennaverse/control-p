extends Node3D


@export var player_scene: PackedScene


func _ready() -> void:
	var new_position: Vector3 = position
	new_position.y -= scale.y * 0.5
	
	var player: CharacterBody3D = player_scene.instantiate()
	player.position = new_position
	player.rotation = global_rotation
	
	get_parent().add_child.call_deferred(player)
