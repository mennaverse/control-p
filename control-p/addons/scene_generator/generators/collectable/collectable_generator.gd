class_name CollectableGenerator
extends Node


const GENERATOR = preload("res://addons/scene_generator/generators/collectable/collectable_generator.tres")


func _generate_all_from_fs() -> void:
	var dir: DirAccess = DirAccess.open(GENERATOR.input_dir)
	DirAccess.make_dir_recursive_absolute(GENERATOR.output_dir)

	var result: Array[Collectable] = []
	_collect_collectable_types(GENERATOR.input_dir, result)
	_generate_all(result)


func _generate_all(collectables: Array[Collectable]) -> void:
	for item in collectables:
		_generate(item)


func _generate(collectable: Collectable) -> String:
	var output_dir = GENERATOR.output_dir
	var instance: Node = GENERATOR.base_scene.instantiate()

	var file_name: String = collectable.name.replace(" ", "_").to_lower()
	var scene_name: String = "collectable_%s.tscn" % file_name

	instance.name = "Collectable" + collectable.name.replace(" ", "")
	instance.collectable = collectable

	if collectable.model_scene:
		var model_instance: Node3D = collectable.model_scene.instantiate()
		model_instance.position = collectable.model_position
		model_instance.position.y += 0.1
		model_instance.scale = collectable.model_scale
		model_instance.rotation_degrees = collectable.model_rotation_degrees
		instance.model_wrapper.add_child(model_instance)
		model_instance.owner = instance

	if collectable.has_light:
		var light: OmniLight3D = OmniLight3D.new()
		light.name = "CollectableLight"
		light.light_color = collectable.light_color
		light.transform.origin = collectable.light_position
		instance.model_wrapper.add_child(light)
		light.owner = instance

	var packed: PackedScene = PackedScene.new()
	packed.pack(instance)

	var output: DirAccess = DirAccess.open(output_dir)
	if not output:
		push_error("Failed to open output directory: %s; %s" % [output_dir, DirAccess.get_open_error()])
		return ""

	output.make_dir_recursive(file_name)
	output.change_dir(file_name)

	var save_path: String = output.get_current_dir().path_join(scene_name)
	var err: Error = ResourceSaver.save(packed, save_path)
	if err != OK:
		push_error("Failed to save collectable: %s" % save_path)

	instance.queue_free()

	print("Generated scene successfully: %s" % save_path)

	EditorInterface.set_main_screen_editor("3D")
	EditorInterface.open_scene_from_path(save_path)
	EditorInterface.close_scene()

	return save_path


func _collect_collectable_types(path: String, result: Array[Collectable]) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		push_warning("Not possible to open directory: %s" % path)
		return
	
	for file in dir.get_files():
		if file.ends_with(".tres"):
			var full_path: String = path.path_join(file)
			var res: Resource = load(full_path)
			if res is Collectable:
				result.append(res)
	
	for subdir in dir.get_directories():
		if subdir.begins_with("."):
			continue
		
		var sub_path: String = path.path_join(subdir)
		_collect_collectable_types(sub_path, result)

