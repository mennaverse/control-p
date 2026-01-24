class_name EnemyGenerator
extends Generator


const GENERATOR = preload("res://addons/scene_generator/generators/enemy/enemy_generator.tres")
const common_properties: Dictionary[String, Variant] = {
	"angles": Vector3(),
}


var sensor_map: Dictionary[String, Node] = {
	EnemyBase.NAV_AGENT_FINISHED_SENSOR: NavAgentFinishedSensor.new(),
	EnemyBase.POSITION_SENSOR: PositionSensor.new(),
	EnemyBase.TARGET_SENSOR: TargetSensor.new(),
	EnemyBase.TIME_SENSOR: TimeSensor.new(),
	EnemyBase.PLAYER_IN_VIEW_SENSOR: PlayerInViewSensor.new(),
}


func _generate_all_from_fs() -> void:
	var result: Array[EnemyType] = []
	_collect_enemy_types(GENERATOR.input_dir, result)
	_generate_all(result)


func _generate_all(array: Array[EnemyType]) -> void:
	var fgd_classes: Array[Resource] = []
	
	for obj in array:
		var fgd_path: String = _generate(obj)
		fgd_classes.append(load(fgd_path))
	
	var fgd_file: FuncGodotFGDFile = FuncGodotFGDFile.new()
	fgd_file.fgd_name = GENERATOR.fgd_name
	fgd_file.target_map_editor = FuncGodotFGDFile.FuncGodotTargetMapEditors.TRENCHBROOM
	fgd_file.entity_definitions = fgd_classes
	
	var output: DirAccess = DirAccess.open(output_dir)
	var save_path: String = output.get_current_dir() + "/" + GENERATOR.fgd_file_name
	var err: Error = ResourceSaver.save(fgd_file, save_path)
	
	if err != OK:
		push_error("Failed to save FGDFile")
	
	print("Generated FGD File successfully: %s" % save_path)


func _generate(obj: EnemyType) -> String:
	base_scene = GENERATOR.base_scene
	output_dir = GENERATOR.output_dir
	var instance: EnemyBase = base_scene.instantiate()
	
	var file_name: String = obj.name
	var scene_name: String = "%s.tscn" % file_name
	
	instance.name = obj.name.to_pascal_case()
	instance.enemy_type = obj
	if obj.model_scene:
		var model_instance: Node3D = obj.model_scene.instantiate()
		model_instance.position = obj.model_position
		model_instance.scale = obj.model_scale
		instance.model.add_child(model_instance)
		model_instance.owner = instance
	
	if obj.shape:
		instance.collision.shape = obj.shape.duplicate()
	
	var required: Array[String] = []
	for state in obj.states:
		for transition in state.transitions:
			var loaded: EnemyTransitionCondition = load(transition.condition.resource_path)
			for sensor in loaded._required_sensors():
				if not required.any(func(s: String) -> bool: return s == sensor):
					required.append(sensor)
	
	for s in required:
		var node: EnemySensor = sensor_map.get(s)
		if not node:
			push_error("Sensor not found: %s" % s)
		
		node = node.duplicate()
		var script: Script = node.get_script()
		node.name = script.get_global_name()
		instance.sensor_runner.add_child(node)
		node.enemy = instance
		node.owner = instance
	
	var packed: PackedScene = PackedScene.new()
	packed.pack(instance)
	
	var output: DirAccess = DirAccess.open(output_dir)
	output.make_dir_recursive(file_name)
	output.change_dir(file_name)
	
	var save_path: String = output.get_current_dir().path_join(scene_name)
	var err: Error = ResourceSaver.save(packed, save_path)
	if err != OK:
		push_error("Failed to save pickup: %s" % save_path)
	
	instance.queue_free()
	
	var fgd_path: String = _generate_fgd(save_path, output.get_current_dir(), obj)
	
	print("Generated scene successfully: %s" % save_path)
	
	EditorInterface.set_main_screen_editor("3D")
	EditorInterface.open_scene_from_path(save_path)
	EditorInterface.close_scene()
	
	return fgd_path


static func _generate_fgd(
		scene_path: String,
		output_path: String,
		obj: EnemyType
) -> String:
	var fgd: FuncGodotFGDModelPointClass = FuncGodotFGDModelPointClass.new()
	fgd.classname = obj.name
	fgd.description = obj.fgd_description
	fgd.scene_file = load(scene_path)
	fgd.models_sub_folder = obj.fgd_models_sub_folder
	fgd.rotation_offset = obj.fgd_rotation_offset
	fgd.auto_apply_to_matching_node_properties = true
	fgd.target_map_editor = FuncGodotFGDModelPointClass.TargetMapEditor.TRENCHBROOM
	fgd.class_properties = common_properties.duplicate()
	for prop_key in obj.fgd_class_properties:
		fgd.class_properties[prop_key] = obj.fgd_class_properties[prop_key]
	
	var file_name: String = "%s.tres" % obj.name
	var save_path: String = output_path.path_join(file_name)
	var err: Error = ResourceSaver.save(fgd, save_path)
	
	if err != OK:
		push_error("Failed to save FGD: %s" % save_path)
	
	print("Generated FGD successfully: %s" % save_path)
	
	return save_path


func _collect_enemy_types(path: String, result: Array[EnemyType]) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		push_warning("Not possible to open directory: %s" % path)
		return
	
	for file in dir.get_files():
		if file.ends_with(".tres"):
			var full_path: String = path.path_join(file)
			var res: Resource = load(full_path)
			if res is EnemyType:
				result.append(res)
	
	for subdir in dir.get_directories():
		if subdir.begins_with("."):
			continue
		
		var sub_path: String = path.path_join(subdir)
		_collect_enemy_types(sub_path, result)
