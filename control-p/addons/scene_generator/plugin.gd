extends EditorPlugin


func _enter_tree() -> void:
	add_tool_menu_item("Generate Pickups", _generate)

func _generate() -> void:
	PickupGenerator.generate()
