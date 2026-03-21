## Manager for BBExt configuration
class_name BBExtConfigManager

const DEFAULT_CONFIG_PATH := "res://bbext_godot_config.tres"
const LEGACY_DEFAULT_CONFIG_PATH := "res://bbext_godot_config.json"
const EDITOR_SETTING_BBEXT_PATH := "bbext_godot/bbext_path"


## Saves configuration to file
func save_config(config_path: String, config_dict: Dictionary, append_log_callback: Callable) -> void:
	if config_path.to_lower().ends_with(".tres"):
		_save_config_resource(config_path, config_dict, append_log_callback)
		return

	var file := FileAccess.open(config_path, FileAccess.WRITE)
	if file == null:
		append_log_callback.call("Could not save configuration to: %s" % config_path)
		return

	file.store_string(JSON.stringify(config_dict, "\t"))
	file.close()
	append_log_callback.call("Configuration saved to: %s" % config_path)


## Loads configuration from file
func load_config(config_path: String, append_log_callback: Callable) -> Dictionary:
	var config := {}

	if config_path.to_lower().ends_with(".tres"):
		config = _load_config_resource(config_path, append_log_callback)
	else:
		config = _load_config_json(config_path, append_log_callback)

	return config


## Saves configuration to TRES file
func _save_config_resource(config_path: String, config_dict: Dictionary, append_log_callback: Callable) -> void:
	var resource_script := load("res://addons/bbext_godot/resources/bbext_godot_config_resource.gd")
	if resource_script == null:
		append_log_callback.call("Could not load config resource script.")
		return

	var config_resource := Resource.new()
	config_resource.set_script(resource_script)
	for key_variant: Variant in config_dict.keys():
		var key := str(key_variant)
		config_resource.set(key, config_dict.get(key_variant))

	var save_error := ResourceSaver.save(config_resource, config_path)
	if save_error != OK:
		append_log_callback.call("Could not save configuration resource to: %s" % config_path)
		return

	append_log_callback.call("Configuration resource saved to: %s" % config_path)


## Loads configuration from TRES file
func _load_config_resource(config_path: String, append_log_callback: Callable) -> Dictionary:
	var config_resource := load(config_path)
	if config_resource == null:
		append_log_callback.call("Could not load configuration resource: %s" % config_path)
		return {}

	return {
		"run_mode": config_resource.get("run_mode"),
		"input_type": config_resource.get("input_type"),
		"input": config_resource.get("input"),
		"output": config_resource.get("output"),
		"manifest": config_resource.get("manifest"),
		"extension": config_resource.get("extension"),
		"scale": config_resource.get("scale"),
		"model_scale": config_resource.get("model_scale"),
		"manifest_spec_input": config_resource.get("manifest_spec_input"),
		"manifest_spec_output": config_resource.get("manifest_spec_output"),
		"manifest_spec_path": config_resource.get("manifest_spec_path"),
		"manifest_spec_name_by": config_resource.get("manifest_spec_name_by"),
		"split_by_texture": config_resource.get("split_by_texture"),
		"split_by_all_declared_textures": config_resource.get("split_by_all_declared_textures"),
		"organize_by_model": config_resource.get("organize_by_model"),
		"organize_by_model_mode": config_resource.get("organize_by_model_mode"),
		"embed_textures": config_resource.get("embed_textures"),
		"export_groups_as_armature": config_resource.get("export_groups_as_armature"),
		"export_animations": config_resource.get("export_animations"),
		"overwrite": config_resource.get("overwrite"),
		"clean_output": config_resource.get("clean_output"),
		"clean_output_godot": config_resource.get("clean_output_godot"),
		"bbmodel_import_override_search_path": config_resource.get("bbmodel_import_override_search_path"),
		"bbmodel_import_override_resources": config_resource.get("bbmodel_import_override_resources")
	}


## Loads configuration from JSON file
func _load_config_json(config_path: String, append_log_callback: Callable) -> Dictionary:
	var file := FileAccess.open(config_path, FileAccess.READ)
	if file == null:
		append_log_callback.call("Could not open configuration: %s" % config_path)
		return {}

	var content := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(content)
	if typeof(parsed) != TYPE_DICTIONARY:
		append_log_callback.call("Invalid configuration file: %s" % config_path)
		return {}

	return parsed as Dictionary


## Gets default configuration path
func get_default_config_path() -> String:
	if FileAccess.file_exists(DEFAULT_CONFIG_PATH):
		return DEFAULT_CONFIG_PATH
	elif FileAccess.file_exists(LEGACY_DEFAULT_CONFIG_PATH):
		return LEGACY_DEFAULT_CONFIG_PATH
	return DEFAULT_CONFIG_PATH


## Loads local bbext path from editor settings
func load_local_bbext_path() -> String:
	var editor_settings := _get_editor_settings()
	if editor_settings == null:
		return ""

	if editor_settings.has_setting(EDITOR_SETTING_BBEXT_PATH):
		return str(editor_settings.get_setting(EDITOR_SETTING_BBEXT_PATH))

	return ""


## Saves local bbext path to editor settings
func save_local_bbext_path(path: String) -> void:
	var editor_settings := _get_editor_settings()
	if editor_settings == null:
		return

	editor_settings.set_setting(EDITOR_SETTING_BBEXT_PATH, path.strip_edges())
	editor_settings.save()


## Gets editor settings
func _get_editor_settings() -> EditorSettings:
	if not Engine.is_editor_hint():
		return null

	return EditorInterface.get_editor_settings()
