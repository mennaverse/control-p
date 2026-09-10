@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_tool_menu_item("Generate All", _generate)
	add_tool_menu_item("Generate Pickups", _generate_pickups)
	# add_tool_menu_item("Generate Enemies", _generate_enemies)
	add_tool_menu_item("Generate Collectables", _generate_collectables)


func _exit_tree() -> void:
	remove_tool_menu_item("Generate All")
	remove_tool_menu_item("Generate Pickups")
	# remove_tool_menu_item("Generate Enemies")
	remove_tool_menu_item("Generate Collectables")


func _generate() -> void:
	_generate_pickups()
	# _generate_enemies()
	_generate_collectables()


func _generate_pickups() -> void:
	var gen: PickupGenerator = PickupGenerator.new()
	gen._generate_all_from_fs()


# func _generate_enemies() -> void:
# 	var gen: EnemyGenerator = EnemyGenerator.new()
# 	gen._generate_all_from_fs()


func _generate_collectables() -> void:
	var gen: CollectableGenerator = CollectableGenerator.new()
	gen._generate_all_from_fs()
