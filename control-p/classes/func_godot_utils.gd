class_name FuncGodotUtils


static func apply_properties(entity_properties: Dictionary, base: Node) -> void:
	if entity_properties.has("angles"):
		var angles: Vector3 = entity_properties["angles"]
		base.set_rotation_from_angles(angles)
	if entity_properties.has("target_name"):
		var target_name: String = entity_properties["target_name"]
		base.target_name = target_name


static func build_complete(group_node: Node, base: EnemyBase) -> void:
	base.set_parent_group(group_node)