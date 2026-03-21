## File operations for generated models
class_name BBExtFileOperations


## Moves generated files to override output directory
func move_generated_files_to_override_output(bbmodel_path: String, base_output_dir: String, override_output_dir: String, extension: String, overwrite_enabled: bool, append_log_callback: Callable) -> void:
	var normalized_base := BBExtPathUtils.to_project_res_path(base_output_dir.strip_edges())
	var normalized_target := BBExtPathUtils.to_project_res_path(override_output_dir.strip_edges())
	if normalized_base == normalized_target:
		return

	var target_absolute := ProjectSettings.globalize_path(normalized_target)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(target_absolute)
	if mkdir_error != OK:
		append_log_callback.call("Could not create override output directory: %s" % normalized_target)
		return

	var source_model_file := _find_generated_model_file(bbmodel_path, normalized_base, extension)
	if source_model_file.is_empty():
		append_log_callback.call("Could not find generated file to move for: %s" % bbmodel_path)
		return

	var target_model_file := normalized_target.path_join(source_model_file.get_file())
	if _move_file(source_model_file, target_model_file, overwrite_enabled, append_log_callback):
		var source_import_file := "%s.import" % source_model_file
		if FileAccess.file_exists(source_import_file):
			_move_file(source_import_file, "%s.import" % target_model_file, overwrite_enabled, append_log_callback)
		append_log_callback.call("Moved generated model to override output: %s" % target_model_file)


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


## Moves file from one location to another
func _move_file(source_path: String, target_path: String, overwrite_enabled: bool, append_log_callback: Callable) -> bool:
	var normalized_source := BBExtPathUtils.to_project_res_path(source_path)
	var normalized_target := BBExtPathUtils.to_project_res_path(target_path)
	if normalized_source == normalized_target:
		return true

	var absolute_source := ProjectSettings.globalize_path(normalized_source)
	var absolute_target := ProjectSettings.globalize_path(normalized_target)

	var absolute_target_parent := normalized_target.get_base_dir()
	if not absolute_target_parent.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(absolute_target_parent))

	if FileAccess.file_exists(normalized_target):
		if not overwrite_enabled:
			append_log_callback.call("Target file already exists and overwrite is disabled: %s" % normalized_target)
			return false
		var remove_error := DirAccess.remove_absolute(absolute_target)
		if remove_error != OK:
			append_log_callback.call("Could not remove existing target file: %s" % normalized_target)
			return false

	var rename_error := DirAccess.rename_absolute(absolute_source, absolute_target)
	if rename_error != OK:
		append_log_callback.call("Could not move file %s -> %s" % [normalized_source, normalized_target])
		return false

	return true
