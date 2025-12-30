@tool
extends Node3D


@export var player_scene: PackedScene
@export var angle: float = 0.0


#func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	#angle = float(entity_properties.get("angle", 0.0))


func _ready() -> void:
	var player: CharacterBody3D = player_scene.instantiate()
	player.position = position
	player.rotation.y = deg_to_rad(angle)
	
	get_parent().add_child.call_deferred(player)
