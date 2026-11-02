class_name FuncGodotUtils


static func apply_properties(properties: Dictionary, base: Node) -> void:
	var group_node: Node = base.get_parent().get_parent()
	group_node.set_editable_instance(base.get_parent(), true)
	if properties.has("angles"):
		var angles: Vector3 = properties["angles"]
		var only_model: bool = properties.get("only_model", false)
		base.set_rotation_from_angles(angles, only_model)
	if properties.has("receivers"):
		var receivers: String = properties["receivers"]
		var receivers_list: Array[String] = []
		receivers_list.assign(receivers.split(" ", false))
		base.receivers = receivers
		base.receivers_array = receivers_list
	if properties.has("order"):
		var order: int = properties["order"]
		base.order = order

	base.diffs.clear()
	for diff: String in properties.get("diff", "easy normal hard nightmare").split(" "):
		if diff.to_snake_case() not in base.diffs:
			base.diffs.append(diff.to_snake_case())


static func build_complete(group_node: Node, base: EnemyBase) -> void:
	base.set_parent_group(group_node)