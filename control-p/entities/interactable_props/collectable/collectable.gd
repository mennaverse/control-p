extends Area3D


@export var id: StringName


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			mesh.transparency = 0.85
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_collectable"):
		body.get_collectable(id)
		queue_free()
