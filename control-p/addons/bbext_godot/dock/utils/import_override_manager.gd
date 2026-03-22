## Manager for model import override handling
class_name BBExtImportOverrideManager

var bbmodel_import_override_resources: PackedStringArray = PackedStringArray()
var bbmodel_import_override_search_path := ""


func _init() -> void:
	pass


## Builds effective overrides from resources
func build_effective_import_overrides() -> Dictionary:
	var merged_overrides := {}

	for resource_path: String in bbmodel_import_override_resources:
		var parsed_entry := _load_import_override_resource_entry(resource_path)
		if parsed_entry.is_empty():
			continue

		var bbmodel_path := str(parsed_entry.get("bbmodel_path", ""))
		var override_data := BBExtOutputParser.safe_dictionary(parsed_entry.get("override", {}))
		if bbmodel_path.is_empty() or override_data.is_empty():
			continue

		merged_overrides[bbmodel_path] = override_data

	return merged_overrides


## Finds override for a specific model
func find_override_for_bbmodel(bbmodel_path: String, overrides: Dictionary) -> Dictionary:
	var target_key := _normalize_override_key(bbmodel_path)
	var target_file_name := bbmodel_path.get_file().to_lower()
	var target_basename := bbmodel_path.get_file().get_basename().to_lower()

	for key_variant: Variant in overrides.keys():
		var key := str(key_variant)
		var normalized_key := _normalize_override_key(key)
		var key_file_name := key.get_file().to_lower()
		var key_basename := key.get_file().get_basename().to_lower()

		if normalized_key == target_key or key_file_name == target_file_name or key_basename == target_basename:
			return BBExtOutputParser.safe_dictionary(overrides.get(key_variant, {}))

	return {}


## Finds all overrides for a model
func find_all_overrides_for_bbmodel(bbmodel_path: String, overrides: Dictionary) -> Array:
	var result: Array = []
	var target_key := _normalize_override_key(bbmodel_path)
	var target_file_name := bbmodel_path.get_file().to_lower()
	var target_basename := bbmodel_path.get_file().get_basename().to_lower()

	for key_variant: Variant in overrides.keys():
		var key := str(key_variant)
		var normalized_key := _normalize_override_key(key)
		var key_file_name := key.get_file().to_lower()
		var key_basename := key.get_file().get_basename().to_lower()

		if normalized_key == target_key or key_file_name == target_file_name or key_basename == target_basename:
			var override_config := BBExtOutputParser.safe_dictionary(overrides.get(key_variant, {}))
			if not override_config.is_empty():
				result.append(override_config)

	return result


## Normalizes override key
func _normalize_override_key(path_value: String) -> String:
	var as_res_path := BBExtPathUtils.to_project_res_path(path_value)
	return as_res_path.replace("\\", "/").to_lower()


## Gets import files from generated output
func get_override_import_files_from_generated_output(bbmodel_path: String, override_config: Dictionary, output_base: String, extension: String) -> PackedStringArray:
	var result := PackedStringArray()
	var output_dir := _resolve_override_output_dir(str(override_config.get("output_dir", "")).strip_edges(), output_base)

	if output_dir.is_empty():
		return result

	var source_model_file := _find_generated_model_file(bbmodel_path, output_dir, extension)
	if source_model_file.is_empty():
		return result

	var import_file := "%s.import" % source_model_file
	if FileAccess.file_exists(import_file):
		result.append(import_file)

	return result


## Applies override to import file
func apply_override_to_import_file(import_file_path: String, override_config: Dictionary, append_log_callback: Callable) -> String:
	var import_config := ConfigFile.new()
	var load_error := import_config.load(import_file_path)
	if load_error != OK:
		append_log_callback.call("Could not load import file for override: %s" % import_file_path)
		return ""

	var params_override := BBExtOutputParser.safe_dictionary(override_config.get("params", {}))
	for param_key_variant: Variant in params_override.keys():
		var param_key := str(param_key_variant)
		import_config.set_value("params", param_key, params_override.get(param_key_variant))

	var node_overrides := BBExtOutputParser.safe_dictionary(override_config.get("node_overrides", {}))
	if not node_overrides.is_empty():
		var subresources := BBExtOutputParser.safe_dictionary(import_config.get_value("params", "_subresources", {}))
		var nodes := BBExtOutputParser.safe_dictionary(subresources.get("nodes", {}))

		for node_key_variant: Variant in node_overrides.keys():
			var node_key := str(node_key_variant)
			var override_values := BBExtOutputParser.safe_dictionary(node_overrides.get(node_key_variant, {}))
			if override_values.is_empty():
				continue

			if node_key == "*":
				for existing_node_key_variant: Variant in nodes.keys():
					var existing_node_key := str(existing_node_key_variant)
					var existing_values := BBExtOutputParser.safe_dictionary(nodes.get(existing_node_key_variant, {}))
					nodes[existing_node_key] = _merge_dictionaries(existing_values, override_values)
			else:
				var current_node_values := BBExtOutputParser.safe_dictionary(nodes.get(node_key, {}))
				nodes[node_key] = _merge_dictionaries(current_node_values, override_values)

		subresources["nodes"] = nodes
		import_config.set_value("params", "_subresources", subresources)

	var save_error := import_config.save(import_file_path)
	if save_error != OK:
		append_log_callback.call("Could not save import override to: %s" % import_file_path)
		return ""

	var source_file := str(import_config.get_value("deps", "source_file", "")).strip_edges()
	if source_file.is_empty():
		source_file = import_file_path.trim_suffix(".import")

	append_log_callback.call("Applied import override: %s" % import_file_path)
	return source_file


## Applies BBExt metadata dictionary as import params
func apply_metadata_to_import_file(import_file_path: String, metadata: Dictionary, append_log_callback: Callable) -> String:
	if metadata.is_empty():
		return ""

	var import_config := ConfigFile.new()
	var load_error := import_config.load(import_file_path)
	if load_error != OK:
		append_log_callback.call("Could not load import file for metadata: %s" % import_file_path)
		return ""

	for metadata_key_variant: Variant in metadata.keys():
		var metadata_key := str(metadata_key_variant).strip_edges()
		if metadata_key.is_empty():
			continue

		# Material selectors (material_0, material_1, ...) are meant for GLTF JSON,
		# not for Godot import params.
		if metadata_key.begins_with("material_"):
			continue

		var metadata_value: Variant = metadata.get(metadata_key_variant)
		var value_type := typeof(metadata_value)
		if value_type == TYPE_DICTIONARY or value_type == TYPE_ARRAY:
			continue

		import_config.set_value("params", metadata_key, metadata_value)

	var save_error := import_config.save(import_file_path)
	if save_error != OK:
		append_log_callback.call("Could not save import metadata to: %s" % import_file_path)
		return ""

	var source_file := str(import_config.get_value("deps", "source_file", "")).strip_edges()
	if source_file.is_empty():
		source_file = import_file_path.trim_suffix(".import")

	append_log_callback.call("Applied import metadata: %s" % import_file_path)
	return source_file


## Creates GLTF variant file for override
func create_gltf_variant_for_override(original_import_file: String, variant_index: int, append_log_callback: Callable) -> String:
	var original_gltf := original_import_file.trim_suffix(".import")
	var gltf_dir := original_gltf.get_base_dir()
	var gltf_basename := original_gltf.get_file().get_basename()
	var gltf_ext := original_gltf.get_extension()
	
	var variant_gltf_relative := "%s/%s_v%d.%s" % [gltf_dir, gltf_basename, variant_index, gltf_ext]
	var variant_import_relative := "%s.import" % variant_gltf_relative
	
	var absolute_original_gltf := ProjectSettings.globalize_path(original_gltf)
	var absolute_original_import := ProjectSettings.globalize_path(original_import_file)
	var absolute_variant_gltf := ProjectSettings.globalize_path(variant_gltf_relative)
	var absolute_variant_import := ProjectSettings.globalize_path(variant_import_relative)
	
	if not FileAccess.file_exists(original_gltf):
		append_log_callback.call("Source GLTF file not found: %s" % original_gltf)
		return ""
	
	if not FileAccess.file_exists(original_import_file):
		append_log_callback.call("Source import file not found: %s" % original_import_file)
		return ""
	
	var gltf_error := DirAccess.copy_absolute(absolute_original_gltf, absolute_variant_gltf)
	if gltf_error != OK:
		append_log_callback.call("Failed to copy GLTF for variant: %s (error code: %d)" % [absolute_variant_gltf, gltf_error])
		return ""
	
	var import_error := DirAccess.copy_absolute(absolute_original_import, absolute_variant_import)
	if import_error != OK:
		append_log_callback.call("Failed to copy .import for variant: %s (error code: %d)" % [absolute_variant_import, import_error])
		DirAccess.remove_absolute(absolute_variant_gltf)
		return ""
	
	append_log_callback.call("Created GLTF variant: %s (from %s)" % [variant_gltf_relative, original_gltf])
	return variant_import_relative


## Loads import override resource entry
func _load_import_override_resource_entry(resource_path: String) -> Dictionary:
	var normalized_resource_path := BBExtPathUtils.to_project_res_path(resource_path.strip_edges())
	if normalized_resource_path.is_empty():
		return {}

	if not FileAccess.file_exists(normalized_resource_path):
		return {}

	var resource := load(normalized_resource_path)
	if resource == null:
		return {}

	if not bool(resource.get("enabled")):
		return {}

	var bbmodel_path := BBExtPathUtils.to_project_res_path(str(resource.get("bbmodel_path")).strip_edges())
	if bbmodel_path.is_empty():
		return {}

	var output_dir := str(resource.get("output_dir")).strip_edges()

	var params_override := {}
	if bool(resource.get("use_meshes_light_baking")):
		params_override["meshes/light_baking"] = int(resource.get("meshes_light_baking"))

	var node_override_values := {}
	if bool(resource.get("use_mesh_instance_gi_mode")):
		node_override_values["mesh_instance/gi_mode"] = int(resource.get("mesh_instance_gi_mode"))
	if bool(resource.get("use_mesh_instance_layers")):
		node_override_values["mesh_instance/layers"] = int(resource.get("mesh_instance_layers"))
	if bool(resource.get("use_mesh_instance_cast_shadow")):
		node_override_values["mesh_instance/cast_shadow"] = int(resource.get("mesh_instance_cast_shadow"))

	var node_overrides := {}
	if not node_override_values.is_empty():
		if bool(resource.get("apply_to_all_nodes")):
			node_overrides["*"] = node_override_values.duplicate(true)
		else:
			for node_path_raw: String in BBExtOutputParser.safe_string_array(resource.get("node_paths")):
				var normalized_node_key := _normalize_node_override_key(node_path_raw)
				if normalized_node_key.is_empty():
					continue
				node_overrides[normalized_node_key] = node_override_values.duplicate(true)

	var override := {
		"output_dir": output_dir,
		"params": params_override,
		"node_overrides": node_overrides
	}

	return {
		"bbmodel_path": bbmodel_path,
		"override": override
	}


## Normalizes node override key
func _normalize_node_override_key(raw_value: String) -> String:
	var value := raw_value.strip_edges()
	if value.is_empty():
		return ""
	if value == "*":
		return "*"
	if value.begins_with("PATH:"):
		return value
	return "PATH:%s" % value


## Resolves override output directory
func _resolve_override_output_dir(raw_output_dir: String, base_output_dir: String) -> String:
	var normalized_base := BBExtPathUtils.to_project_res_path(base_output_dir.strip_edges())
	var raw := raw_output_dir.strip_edges()
	if raw.is_empty():
		return normalized_base

	if raw.begins_with("res://") or raw.begins_with("user://"):
		return BBExtPathUtils.to_project_res_path(raw)

	var normalized_raw := raw.replace("\\", "/")
	var is_windows_absolute := normalized_raw.length() >= 3 and normalized_raw[1] == ":" and normalized_raw[2] == "/"
	var is_unix_absolute := normalized_raw.begins_with("/")
	if is_windows_absolute or is_unix_absolute:
		return BBExtPathUtils.to_project_res_path(raw)

	if normalized_base.is_empty():
		return BBExtPathUtils.to_project_res_path(raw)

	return normalized_base.path_join(normalized_raw).simplify_path()


## Finds generated model file
func _find_generated_model_file(bbmodel_path: String, output_base: String, extension: String) -> String:
	var model_name := bbmodel_path.get_file().get_basename()
	var candidates := PackedStringArray([
		"%s/%s.%s" % [output_base.trim_suffix("/"), model_name, extension],
		"%s/%s/%s.%s" % [output_base.trim_suffix("/"), model_name, model_name, extension]
	])

	for candidate: String in candidates:
		var normalized_candidate := BBExtPathUtils.to_project_res_path(candidate.replace("\\", "/"))
		if FileAccess.file_exists(normalized_candidate):
			return normalized_candidate

	return ""


## Merges dictionaries
func _merge_dictionaries(base_dict: Dictionary, patch_dict: Dictionary) -> Dictionary:
	var result := base_dict.duplicate(true)
	for key_variant: Variant in patch_dict.keys():
		var key := str(key_variant)
		result[key] = patch_dict.get(key_variant)
	return result


## Finds override resources recursively
func find_override_resources_recursive(root_path: String, append_log_callback: Callable) -> PackedStringArray:
	var result := PackedStringArray()
	var normalized_root := BBExtPathUtils.to_project_res_path(root_path.strip_edges())
	if normalized_root.is_empty():
		return result

	_collect_override_resources_recursive(normalized_root, result, append_log_callback)
	return result


## Collects override resources recursively
func _collect_override_resources_recursive(directory_path: String, result: PackedStringArray, append_log_callback: Callable) -> void:
	var dir := DirAccess.open(directory_path)
	if dir == null:
		append_log_callback.call("Could not open override resource search path: %s" % directory_path)
		return

	dir.list_dir_begin()
	while true:
		var entry_name := dir.get_next()
		if entry_name.is_empty():
			break
		if entry_name.begins_with("."):
			continue

		var entry_path := directory_path.path_join(entry_name)
		if dir.current_is_dir():
			_collect_override_resources_recursive(entry_path, result, append_log_callback)
			continue

		if not entry_name.to_lower().ends_with(".tres"):
			continue

		var resource := load(entry_path)
		if resource == null:
			continue
		if not (resource is BBModelImportOverrideResource):
			continue

		if not result.has(entry_path):
			result.append(entry_path)
	dir.list_dir_end()
