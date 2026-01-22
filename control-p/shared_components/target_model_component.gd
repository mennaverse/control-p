class_name TargetModelComponent
extends Node


@export var target_nodes: Array[NodePath]

var targets: Array[MeshInstance3D] = []


func _ready() -> void:
	for path in target_nodes:
		var node: Node = get_node_or_null(path)
		if node and node is Node3D:
			targets.append_array(node.find_children("*", "MeshInstance3D"))
