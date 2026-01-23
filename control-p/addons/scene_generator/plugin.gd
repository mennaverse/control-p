@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_tool_menu_item("Generate All", _generate)


func _exit_tree() -> void:
	remove_tool_menu_item("Generate All")


func _generate() -> void:
	_generate_pickups()
	_generate_enemies()


func _generate_pickups() -> void:
	var gen: PickupGenerator = PickupGenerator.new()
	gen._generate_all_from_fs()


func _generate_enemies() -> void:
	var gen: EnemyGenerator = EnemyGenerator.new()
	gen._generate_all_from_fs()
