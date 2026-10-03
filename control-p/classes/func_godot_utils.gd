class_name FuncGodotUtils


static func apply_properties(entity_properties: Dictionary, base: Node) -> void:
	var group_node: Node = base.get_parent().get_parent()
	group_node.set_editable_instance(base.get_parent(), true)
	if entity_properties.has("angles"):
		var angles: Vector3 = entity_properties["angles"]
		base.set_rotation_from_angles(angles)
	if entity_properties.has("receivers"):
		var receivers: String = entity_properties["receivers"]
		var receivers_list: Array[String] = []
		receivers_list.assign(receivers.split(" ", false))
		base.receivers = receivers
		base.receivers_array = receivers_list
	if entity_properties.has("order"):
		var order: int = entity_properties["order"]
		base.order = order


static func build_complete(group_node: Node, base: EnemyBase) -> void:
	base.set_parent_group(group_node)