class_name PickupGenerator
extends Generator


const PICKUP_GENERATOR = preload("res://addons/scene_generator/generators/pickup/pickup_generator.tres")
const common_properties: Dictionary[String, Variant] = {
	"angles": Vector3(),
	"recover_secs": 5.0,
	"recoverable": false,
}


func _generate_all_from_fs() -> void:
	var dir: DirAccess = DirAccess.open(PICKUP_GENERATOR.input_dir)
	var result: Array[Pickup] = []
	
	for file in dir.get_files():
		if file.ends_with(".tres"):
			var res: Resource = load(dir.get_current_dir() + "/" + file)
			if res is Pickup:
				result.append(res)
	
	_generate_all(result)


func _generate_all(pickups: Array[Pickup]) -> void:
	var fgd_classes: Array[Resource] = []
	
	for pickup in pickups:
		var fgd_path: String = _generate(pickup)
		fgd_classes.append(load(fgd_path))
	
	var fgd_file: FuncGodotFGDFile = FuncGodotFGDFile.new()
	fgd_file.fgd_name = "Pickups"
	fgd_file.target_map_editor = FuncGodotFGDFile.FuncGodotTargetMapEditors.TRENCHBROOM
	fgd_file.entity_definitions = fgd_classes
	
	var save_path: String = "res://entities/pickups/pickups_fgd.tres"
	var err: Error = ResourceSaver.save(fgd_file, save_path)
	
	if err != OK:
		push_error("Failed to save FGDFile")
	
	print("Generated FGD File successfully: %s" % save_path)


func _generate(pickup: Pickup) -> String:
	base_scene = PICKUP_GENERATOR.base_scene
	output_dir = PICKUP_GENERATOR.output_dir
	var instance: PickupBase = base_scene.instantiate()
	
	var file_name: String = pickup.out_file_name
	var scene_name: String = "%s.tscn" % file_name
	
	instance.name = pickup.out_file_name.to_pascal_case()
	instance.pickup = pickup
	if pickup.model_scene:
		var model_instance: Node3D = pickup.model_scene.instantiate()
		model_instance.scale = pickup.model_scale
		model_instance.position = pickup.model_position
		instance.model.add_child(model_instance)
		model_instance.owner = instance
	if pickup.shape:
		instance.collision.shape = pickup.shape.duplicate()
	
	var packed: PackedScene = PackedScene.new()
	packed.pack(instance)
	
	var output: DirAccess = DirAccess.open(output_dir)
	output.make_dir_recursive(file_name)
	output.change_dir(file_name)
	
	var save_path: String = output.get_current_dir() + "/" + scene_name
	var err: Error = ResourceSaver.save(packed, save_path)
	if err != OK:
		push_error("Failed to save pickup: %s" % save_path)
	
	instance.queue_free()
	
	var fgd_path: String = _generate_fgd(save_path, output.get_current_dir(), pickup)
	
	print("Generated scene successfully: %s" % save_path)
	
	EditorInterface.set_main_screen_editor("3D")
	EditorInterface.open_scene_from_path(save_path)
	EditorInterface.close_scene()
	
	return fgd_path


static func _generate_fgd(
		scene_path: String,
		output_path: String,
		pickup: Pickup
) -> String:
	var fgd: FuncGodotFGDModelPointClass = FuncGodotFGDModelPointClass.new()
	fgd.classname = pickup.out_file_name
	fgd.description = pickup.fgd_description
	fgd.scene_file = load(scene_path)
	fgd.models_sub_folder = pickup.fgd_models_sub_folder
	fgd.rotation_offset = pickup.fgd_rotation_offset
	fgd.auto_apply_to_matching_node_properties = true
	fgd.target_map_editor = FuncGodotFGDModelPointClass.TargetMapEditor.TRENCHBROOM
	fgd.class_properties = common_properties.duplicate()
	for prop_key in pickup.fgd_class_properties:
		fgd.class_properties[prop_key] = pickup.fgd_class_properties[prop_key]
	
	var file_name: String = "%s.tres" % pickup.out_file_name
	var save_path: String = output_path + "/" + file_name
	var err := ResourceSaver.save(fgd, save_path)
	
	if err != OK:
		push_error("Failed to save FGD: %s" % save_path)
	
	print("Generated FGD successfully: %s" % save_path)
	
	return save_path
