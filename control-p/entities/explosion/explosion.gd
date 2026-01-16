class_name Explosion
extends Node3D


@export var model: Node3D


func _ready() -> void:
	var meshes: Array[Node] = model.find_children("*", "MeshInstance3D")
	
	for mesh in meshes:
		if mesh is MeshInstance3D:
			mesh.transparency = 0.8
	
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector3.ZERO, 1.0)
	tween.finished.connect(queue_free)
