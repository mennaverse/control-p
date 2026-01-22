class_name TransparencyComponent
extends Node


@export var target_nodes: Array[NodePath]

var targets: Array[Node3D] = []


func _ready() -> void:
	for path in target_nodes:
		var node: Node = get_node_or_null(path)
		if node and node is Node3D:
			targets.append_array(node.find_children("*", "MeshInstance3D"))
	
	for t in targets:
		if t is MeshInstance3D:
			var mat: Material = t.get_active_material(0)
			if mat:
				t.set_surface_override_material(0, mat.duplicate())


func disable(transparent_percentage: float = 0.65) -> void:
	for t in targets:
		var mat: Material = t.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			t.transparency = transparent_percentage


func enable() -> void:
	for t in targets:
		var mat: Material = t.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			t.transparency = 0.0
