extends Node3D


@export var player_scene: PackedScene
@export var angle: float = 0.0


func _ready() -> void:
	var new_position: Vector3 = position
	new_position.y -= scale.y * 0.5
	
	var player: CharacterBody3D = player_scene.instantiate()
	player.position = new_position
	player.rotation.y = deg_to_rad(angle)
	
	get_parent().add_child.call_deferred(player)
