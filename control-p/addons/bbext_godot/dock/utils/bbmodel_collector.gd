## Collector for .bbmodel files from directory
class_name BBModelCollector


## Collects all models for export
func collect_target_bbmodels(input_value: String, is_file_mode: bool) -> PackedStringArray:
	var input_value_trimmed := input_value.strip_edges()
	if input_value_trimmed.is_empty():
		return PackedStringArray()

	if is_file_mode:
		var file_path := BBExtPathUtils.to_project_res_path(input_value_trimmed)
		if file_path.to_lower().ends_with(".bbmodel"):
			return PackedStringArray([file_path])
		return PackedStringArray()

	return collect_bbmodels_from_directory(input_value_trimmed)


## Collects .bbmodel files from directory
func collect_bbmodels_from_directory(directory_path: String) -> PackedStringArray:
	var collected: Array[String] = []
	var absolute_directory := BBExtPathUtils.canonicalize_cli_path(directory_path)
	_collect_bbmodels_from_directory_recursive(absolute_directory, collected)

	var result := PackedStringArray()
	for absolute_file: String in collected:
		var res_file := BBExtPathUtils.to_project_res_path(absolute_file)
		if not result.has(res_file):
			result.append(res_file)

	return result


## Recursively collects .bbmodel from directories
func _collect_bbmodels_from_directory_recursive(absolute_directory: String, collected: Array[String]) -> void:
	var dir := DirAccess.open(absolute_directory)
	if dir == null:
		return

	dir.list_dir_begin()
	while true:
		var entry_name := dir.get_next()
		if entry_name.is_empty():
			break
		if entry_name.begins_with("."):
			continue

		var child_path := absolute_directory.path_join(entry_name)
		if dir.current_is_dir():
			_collect_bbmodels_from_directory_recursive(child_path, collected)
		elif entry_name.to_lower().ends_with(".bbmodel"):
			collected.append(child_path)
	dir.list_dir_end()
