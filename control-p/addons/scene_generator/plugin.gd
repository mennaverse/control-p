@tool
extends EditorPlugin


const PICKUP_GENERATOR = \
	preload("res://addons/scene_generator/generators/pickup/pickup_generator.tres")


func _enter_tree() -> void:
	add_tool_menu_item("Generate All", _generate)


func _exit_tree() -> void:
	remove_tool_menu_item("Generate All")


func _generate() -> void:
	_generate_pickups()


func _generate_pickups() -> void:
	var pickup_generator: PickupGenerator = PickupGenerator.new()
	pickup_generator._generate_all_from_fs()
