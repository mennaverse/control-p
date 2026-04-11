## Path manipulation utilities
class_name BBExtPathUtils


## Converts paths to project res:// format
static func to_project_res_path(path: String) -> String:
	if path.begins_with("res://"):
		return path

	var normalized_path := path.replace("\\", "/")
	var project_root := ProjectSettings.globalize_path("res://").replace("\\", "/")

	if normalized_path == project_root:
		return "res://"

	if normalized_path.begins_with(project_root):
		var relative_path := normalized_path.trim_prefix(project_root)
		relative_path = relative_path.trim_prefix("/")
		return "res://%s" % relative_path

	return path


## Canonicalizes paths for CLI usage
static func canonicalize_cli_path(path: String) -> String:
	var value := path.strip_edges()
	if value.is_empty():
		return value

	if value.begins_with("res://") or value.begins_with("user://"):
		return ProjectSettings.globalize_path(value).replace("\\", "/")

	var normalized := value.replace("\\", "/")
	var is_windows_absolute := normalized.length() >= 3 and normalized[1] == ":" and normalized[2] == "/"
	var is_unix_absolute := normalized.begins_with("/")

	if is_windows_absolute or is_unix_absolute:
		return normalized

	var project_root := ProjectSettings.globalize_path("res://").replace("\\", "/")
	return project_root.path_join(normalized).simplify_path()


## Resolves the bbext executable path
static func resolve_bbext_executable(raw_value: String) -> String:
	if raw_value.is_empty():
		return "bbext"

	var lowercase := raw_value.to_lower()
	if lowercase.ends_with(".exe") or lowercase.ends_with(".cmd") or lowercase.ends_with(".bat"):
		return raw_value

	var possible_paths := PackedStringArray([
		raw_value.path_join("bbext.exe"),
		raw_value.path_join("bbext.cmd"),
		raw_value.path_join("bbext.bat"),
		raw_value.path_join("bbext")
	])

	for possible_path: String in possible_paths:
		if FileAccess.file_exists(possible_path):
			return possible_path

	return raw_value


## Converts float to CLI argument
static func float_to_arg(value: float) -> String:
	return ("%.4f" % value).rstrip("0").rstrip(".")


## Builds shell command from executable and arguments
static func build_shell_command(executable: String, args: PackedStringArray) -> String:
	var command_parts := PackedStringArray()
	command_parts.append("\"%s\"" % executable)
	for arg: String in args:
		command_parts.append("\"%s\"" % arg.replace("\"", "\\\""))
	return " ".join(command_parts)
