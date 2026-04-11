## Builder for BBExt command line arguments
class_name BBExtArgsBuilder

const RunMode = {
	"INPUT": 0,
	"MANIFEST": 1
}


## Validates required paths
func validate_required_paths(source: String, target: String, manifest: String, is_manifest_mode: bool) -> String:
	if is_manifest_mode:
		var manifest_path := manifest.strip_edges()
		if manifest_path.is_empty():
			return "Set --manifest before running."
		if not FileAccess.file_exists(BBExtPathUtils.to_project_res_path(manifest_path)):
			return "Manifest file not found: %s" % manifest_path
		return ""

	if source.strip_edges().is_empty():
		return "Set --input before running."
	if target.strip_edges().is_empty():
		return "Set --output before running."
	return ""


## Builds BBExt command line arguments
func build_bbext_args(is_manifest_mode: bool, source: String, target: String, manifest: String, common_args_dict: Dictionary) -> PackedStringArray:
	if is_manifest_mode:
		return _build_bbext_manifest_args(manifest, common_args_dict)
	return _build_bbext_args_for_paths(source, target, common_args_dict)


## Builds arguments for manifest mode
func _build_bbext_manifest_args(manifest: String, common_args_dict: Dictionary) -> PackedStringArray:
	var args := PackedStringArray()
	args.append_array(["--manifest", BBExtPathUtils.canonicalize_cli_path(manifest.strip_edges())])
	# Manifest mode performs clean-output in plugin flow before execution,
	# so do not forward --clean-output to bbext arguments.
	var manifest_args_dict := common_args_dict.duplicate(true)
	manifest_args_dict["clean_output"] = false
	_append_common_export_args(args, manifest_args_dict)
	return args


## Builds arguments for input/output mode
func _build_bbext_args_for_paths(input_path: String, output_path: String, common_args_dict: Dictionary) -> PackedStringArray:
	var args := PackedStringArray()
	args.append_array(["--input", BBExtPathUtils.canonicalize_cli_path(input_path)])
	args.append_array(["--output", BBExtPathUtils.canonicalize_cli_path(output_path)])
	_append_common_export_args(args, common_args_dict)
	return args


## Appends common export arguments
func _append_common_export_args(args: PackedStringArray, common_args_dict: Dictionary) -> void:
	var extension := str(common_args_dict.get("extension", "gltf"))
	var scale := float(common_args_dict.get("scale", 0.0625))
	var model_scale := float(common_args_dict.get("model_scale", 0.0625))
	var split_by_texture := bool(common_args_dict.get("split_by_texture", false))
	var split_by_all_declared_textures := bool(common_args_dict.get("split_by_all_declared_textures", false))
	var organize_by_model := bool(common_args_dict.get("organize_by_model", false))
	var organize_by_model_mode := str(common_args_dict.get("organize_by_model_mode", "file-name"))
	var embed_textures := bool(common_args_dict.get("embed_textures", false))
	var export_groups_as_armature := bool(common_args_dict.get("export_groups_as_armature", false))
	var export_animations := bool(common_args_dict.get("export_animations", false))
	var overwrite := bool(common_args_dict.get("overwrite", false))
	var clean_output := bool(common_args_dict.get("clean_output", false))
	var clean_output_godot := bool(common_args_dict.get("clean_output_godot", false))

	args.append_array(["--ext", extension])
	args.append_array(["--scale", BBExtPathUtils.float_to_arg(scale)])
	args.append_array(["--model-scale", BBExtPathUtils.float_to_arg(model_scale)])

	if split_by_texture:
		args.append("--split-by-texture")
	if split_by_all_declared_textures:
		args.append("--split-by-all-declared-textures")
	if organize_by_model:
		args.append("--organize-by-model")
		args.append(organize_by_model_mode)
	if embed_textures:
		args.append("--embed-textures")
	if export_groups_as_armature:
		args.append("--export-groups-as-armature")
	if export_animations:
		args.append("--export-animations")
	if overwrite:
		args.append("--overwrite")
	if clean_output:
		args.append("--clean-output")
	if clean_output_godot:
		args.append("--clean-output-godot")
	args.append("--json")


## Gathers common arguments from UI components
func gather_common_args(ui_components: Dictionary) -> Dictionary:
	return {
		"extension": _get_selected_extension(ui_components),
		"scale": ui_components.get("scale_spin", SpinBox.new()).value,
		"model_scale": ui_components.get("model_scale_spin", SpinBox.new()).value,
		"split_by_texture": ui_components.get("split_by_texture_toggle", CheckBox.new()).button_pressed,
		"split_by_all_declared_textures": ui_components.get("split_by_all_declared_textures_toggle", CheckBox.new()).button_pressed,
		"organize_by_model": ui_components.get("organize_by_model_toggle", CheckBox.new()).button_pressed,
		"organize_by_model_mode": _get_organize_by_model_mode(ui_components),
		"embed_textures": ui_components.get("embed_textures_toggle", CheckBox.new()).button_pressed,
		"export_groups_as_armature": ui_components.get("export_groups_as_armature_toggle", CheckBox.new()).button_pressed,
		"export_animations": ui_components.get("export_animations_toggle", CheckBox.new()).button_pressed,
		"overwrite": ui_components.get("overwrite_toggle", CheckBox.new()).button_pressed,
		"clean_output": ui_components.get("clean_output_toggle", CheckBox.new()).button_pressed,
		"clean_output_godot": ui_components.get("clean_output_godot_toggle", CheckBox.new()).button_pressed,
	}


## Gets selected extension
func _get_selected_extension(ui_components: Dictionary) -> String:
	var ext_option = ui_components.get("extension_option", OptionButton.new())
	if ext_option.selected < 0:
		return "gltf"
	return ext_option.get_item_text(ext_option.selected)


## Gets organize by model mode
func _get_organize_by_model_mode(ui_components: Dictionary) -> String:
	var mode_option = ui_components.get("organize_by_model_mode_option", OptionButton.new())
	if mode_option.selected < 0:
		return "file-name"
	return mode_option.get_item_text(mode_option.selected)
