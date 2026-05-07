extends Area3D


@export var collectable_name: StringName = &"printer"


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			mesh.transparency = 0.85
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_collectable"):
		body.get_collectable(collectable_name)
		queue_free()
