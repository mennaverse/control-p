@tool
extends Area3D


const LAVA_MATERIAL = preload("uid://by61w8718upc0")

@export var damage: int = 7
@export var damage_every_x_seconds: float = 0.7


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	for child in get_children():
		if child is MeshInstance3D:
			child.material_overlay = LAVA_MATERIAL
			child.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("start_taking_damage"):
		body.start_taking_damage(damage, damage_every_x_seconds)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method("stop_taking_damage"):
		body.stop_taking_damage()
