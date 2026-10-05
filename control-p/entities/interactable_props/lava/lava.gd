@tool
extends Area3D


static var lava_material: StandardMaterial3D

@export var damage: int = 7
@export var damage_every_x_seconds: float = 0.7


func _func_godot_apply_properties(properties: Dictionary) -> void:
	if properties.has("damage"):
		damage = properties["damage"]
	if properties.has("damage_every_x_seconds"):
		damage_every_x_seconds = properties["damage_every_x_seconds"]
	if properties.has("lava_angle"):
		for child in get_children():
			if child is MeshInstance3D:
				child.set_instance_shader_parameter("angle", properties["lava_angle"])


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("start_taking_damage"):
		body.start_taking_damage(damage, damage_every_x_seconds)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method("stop_taking_damage"):
		body.stop_taking_damage()
