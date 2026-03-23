## Script principal do dock - refatorado com utils
@tool
extends Control

const DEFAULT_CONFIG_PATH := "res://bbext_godot_config.tres"
const EDITOR_SETTING_BBEXT_PATH := "bbext_godot/bbext_path"

enum RunMode {
	INPUT,
	MANIFEST
}

# Interface References
@onready var root_vbox: VBoxContainer = %SettingsContainer
@onready var bbext_path_line_edit: LineEdit = %BBExtPathLineEdit
@onready var bbext_path_find_button: Button = %BBExtPathFindButton
@onready var source_line_edit: LineEdit = %SourceLineEdit
@onready var source_find_button: Button = %SourceFindButton
@onready var target_line_edit: LineEdit = %TargetLineEdit
@onready var target_find_button: Button = %TargetFindButton
@onready var generate_button: Button = %GenerateButton
@onready var log_rich_label: RichTextLabel = %LogRichLabel
@onready var clear_log_button: Button = %ClearLogButton

# Dynamic UI Components
var ui_components := {}

# Manager Instances
var ui_builder: BBExtUIBuilder
var dialog_manager: BBExtDialogManager
var command_executor: BBExtCommandExecutor
var config_manager: BBExtConfigManager
var args_builder: BBExtArgsBuilder
var ui_display: BBExtUIDisplay
var import_override_manager: BBExtImportOverrideManager
var manifest_spec_manager: BBExtManifestSpecManager
var file_operations: BBExtFileOperations
var bbmodel_collector: BBModelCollector

# State
var pending_input_models: PackedStringArray = PackedStringArray()
var pending_effective_overrides: Dictionary = {}
var pending_base_output_dir := ""
var streamed_lines_processed := 0
var pending_material_metadata_tasks: Array = []
var pending_material_reimport_sources: PackedStringArray = PackedStringArray()
var pending_material_reimport_stage := 0


func _ready() -> void:
	if not Engine.is_editor_hint():
		return

	_initialize_managers()
	_build_ui()
	_setup_signals()
	_load_config()

	generate_button.disabled = false


func _process(_delta: float) -> void:
	if not command_executor.is_command_thread_running():
		return

	var live_lines := command_executor.get_stream_output_lines()
	if streamed_lines_processed < live_lines.size():
		for line_idx: int in range(streamed_lines_processed, live_lines.size()):
			ui_display.append_cli_output_line(str(live_lines[line_idx]))
		streamed_lines_processed = live_lines.size()

	var result := command_executor.wait_command_thread_result()
	if result.is_empty():
		return
	var result_kind := str(result.get("kind", command_executor.get_command_thread_kind()))
	_handle_command_thread_result(result_kind, result)


func _exit_tree() -> void:
	_disconnect_editor_filesystem_signals()
	_clear_pending_material_reimport_state()
	command_executor.cleanup()


## Initializes all managers
func _initialize_managers() -> void:
	ui_builder = BBExtUIBuilder.new(root_vbox, generate_button, log_rich_label)
	dialog_manager = BBExtDialogManager.new(ui_builder)
	command_executor = BBExtCommandExecutor.new()
	config_manager = BBExtConfigManager.new()
	args_builder = BBExtArgsBuilder.new()
	ui_display = BBExtUIDisplay.new(log_rich_label)
	import_override_manager = BBExtImportOverrideManager.new()
	manifest_spec_manager = BBExtManifestSpecManager.new()
	file_operations = BBExtFileOperations.new()
	bbmodel_collector = BBModelCollector.new()


## Builds the dynamic UI
func _build_ui() -> void:
	ui_components = ui_builder.build_dynamic_ui()
	manifest_spec_manager.setup_manifest_spec_dialog(ui_builder, ui_display.append_log)


## Configures interface signals
func _setup_signals() -> void:
	bbext_path_find_button.pressed.connect(_on_bbext_find_pressed)
	bbext_path_line_edit.text_changed.connect(_on_bbext_path_text_changed)
	clear_log_button.pressed.connect(log_rich_label.clear)
	ui_components["run_mode_option"].item_selected.connect(_on_run_mode_selected)
	ui_components["organize_by_model_toggle"].toggled.connect(_on_organize_by_model_toggled)
	source_find_button.pressed.connect(_on_source_find_pressed)
	target_find_button.pressed.connect(_on_target_find_pressed)
	ui_components["manifest_spec_path_main_find_button"].pressed.connect(_on_manifest_spec_path_find_pressed)
	ui_components["manifest_find_button"].pressed.connect(_on_manifest_find_pressed)

	generate_button.pressed.connect(_on_generate_pressed)
	ui_components["copy_command_button"].pressed.connect(_on_copy_command_pressed)

	ui_components["save_config_button"].pressed.connect(_on_save_config_pressed)
	ui_components["load_config_button"].pressed.connect(_on_load_config_pressed)

	dialog_manager.file_dialog.file_selected.connect(_on_file_dialog_file_selected)
	dialog_manager.file_dialog.dir_selected.connect(_on_file_dialog_dir_selected)
	_connect_editor_filesystem_signals()


## Loads initial configuration
func _load_config() -> void:
	var config_path := config_manager.get_default_config_path()
	if FileAccess.file_exists(config_path):
		_load_config_from_path(config_path)
	
	var bbext_path := config_manager.load_local_bbext_path()
	if not bbext_path.is_empty():
		bbext_path_line_edit.text = bbext_path


## Handles file dialog
func _on_file_dialog_file_selected(path: String) -> void:
	var purpose := dialog_manager.get_current_dialog_purpose()
	match purpose:
		BBExtDialogManager.DialogPurpose.SELECT_BBEXT_PATH:
			bbext_path_line_edit.text = path
			config_manager.save_local_bbext_path(path)
		BBExtDialogManager.DialogPurpose.SELECT_INPUT:
			source_line_edit.text = BBExtPathUtils.to_project_res_path(path)
		BBExtDialogManager.DialogPurpose.SELECT_MANIFEST:
			ui_components["manifest_path_line_edit"].text = BBExtPathUtils.to_project_res_path(path)
		BBExtDialogManager.DialogPurpose.SELECT_MANIFEST_SPEC_PATH:
			var selected_path := BBExtPathUtils.to_project_res_path(path)
			if ui_components.get("manifest_spec_path_main_line_edit"):
				ui_components["manifest_spec_path_main_line_edit"].text = selected_path
			if manifest_spec_manager.manifest_spec_path_line_edit:
				manifest_spec_manager.manifest_spec_path_line_edit.text = selected_path
		BBExtDialogManager.DialogPurpose.SELECT_CONFIG_LOAD, BBExtDialogManager.DialogPurpose.SELECT_CONFIG_SAVE:
			ui_components["config_path_line_edit"].text = path

	dialog_manager.clear_dialog_purpose()


func _on_file_dialog_dir_selected(path: String) -> void:
	var purpose := dialog_manager.get_current_dialog_purpose()
	match purpose:
		BBExtDialogManager.DialogPurpose.SELECT_INPUT:
			source_line_edit.text = BBExtPathUtils.to_project_res_path(path)
		BBExtDialogManager.DialogPurpose.SELECT_OUTPUT:
			target_line_edit.text = BBExtPathUtils.to_project_res_path(path)
		BBExtDialogManager.DialogPurpose.SELECT_MANIFEST_SPEC_INPUT:
			manifest_spec_manager.manifest_spec_input_line_edit.text = BBExtPathUtils.to_project_res_path(path)

	dialog_manager.clear_dialog_purpose()


## Button Handlers
func _on_bbext_find_pressed() -> void:
	dialog_manager.open_bbext_dialog()


func _on_source_find_pressed() -> void:
	dialog_manager.open_source_dialog(ui_components["input_type_option"])


func _on_manifest_find_pressed() -> void:
	dialog_manager.open_manifest_dialog()


func _on_target_find_pressed() -> void:
	dialog_manager.open_target_dialog()


func _on_manifest_spec_path_find_pressed() -> void:
	dialog_manager.open_manifest_spec_path_dialog()


## Execution Mode Handlers
func _on_run_mode_selected(_index: int) -> void:
	_refresh_run_mode_ui()


func _refresh_run_mode_ui() -> void:
	var is_manifest_mode := _is_manifest_mode()

	source_line_edit.editable = not is_manifest_mode
	source_find_button.disabled = is_manifest_mode
	ui_components["input_type_option"].disabled = is_manifest_mode

	target_line_edit.editable = not is_manifest_mode
	target_find_button.disabled = is_manifest_mode

	ui_components["manifest_path_line_edit"].editable = is_manifest_mode
	ui_components["manifest_find_button"].disabled = not is_manifest_mode


func _is_manifest_mode() -> bool:
	if ui_components.get("run_mode_option") == null:
		return false
	return ui_components["run_mode_option"].selected == RunMode.MANIFEST


## Generate Button Handler
func _on_generate_pressed() -> void:
	var validation_error := args_builder.validate_required_paths(
		source_line_edit.text,
		target_line_edit.text,
		ui_components["manifest_path_line_edit"].text if ui_components.get("manifest_path_line_edit") else "",
		_is_manifest_mode()
	)
	if not validation_error.is_empty():
		ui_display.append_log(validation_error)
		return

	if _is_manifest_mode():
		_execute_manifest_run()
		return

	_execute_input_run()


func _execute_manifest_run() -> void:
	if ui_components.get("clean_output_toggle", CheckBox.new()).button_pressed:
		_clean_manifest_outputs_and_scan()

	var executable := BBExtPathUtils.resolve_bbext_executable(bbext_path_line_edit.text.strip_edges())
	executable = BBExtPathUtils.canonicalize_cli_path(executable)
	var common_args := args_builder.gather_common_args(ui_components)
	var args := args_builder.build_bbext_args(_is_manifest_mode(), "", "", ui_components["manifest_path_line_edit"].text, common_args)
	var command := BBExtPathUtils.build_shell_command(executable, args)

	generate_button.disabled = true
	ui_display.append_status("Starting BBExt generate in manifest mode...", "yellow")
	ui_display.append_log("$ %s" % command)

	if not command_executor.start_streaming_process(command, "manifest_run", ui_display.append_log):
		generate_button.disabled = false
		ui_display.append_status("Could not start manifest execution stream.", "red")
	else:
		streamed_lines_processed = 0


func _clean_manifest_outputs_and_scan() -> void:
	var manifest_path := str(ui_components.get("manifest_path_line_edit", LineEdit.new()).text).strip_edges()
	if manifest_path.is_empty():
		ui_display.append_status("Clean output skipped: manifest path is empty.", "yellow")
		return

	var manifest_res_path := BBExtPathUtils.to_project_res_path(manifest_path)
	if not FileAccess.file_exists(manifest_res_path):
		ui_display.append_status("Clean output skipped: manifest not found (%s)." % manifest_res_path, "yellow")
		return

	var manifest_text := FileAccess.get_file_as_string(manifest_res_path)
	if manifest_text.is_empty():
		ui_display.append_status("Clean output skipped: manifest is empty.", "yellow")
		return

	var parsed_manifest: Variant = JSON.parse_string(manifest_text)
	if typeof(parsed_manifest) != TYPE_DICTIONARY:
		ui_display.append_status("Clean output skipped: invalid manifest JSON.", "yellow")
		return

	var manifest_dict := parsed_manifest as Dictionary
	var models: Array = BBExtOutputParser.safe_array(manifest_dict.get("models", []))
	if models.is_empty():
		ui_display.append_status("Clean output: no manifest outputs to delete.", "yellow")
		return

	var deleted_count := 0
	for model_variant: Variant in models:
		var model_dict := BBExtOutputParser.safe_dictionary(model_variant)
		var output_path := str(model_dict.get("output", "")).strip_edges()
		if output_path.is_empty():
			continue

		var output_res_path := BBExtPathUtils.to_project_res_path(output_path)
		deleted_count += _delete_manifest_output_artifacts(output_res_path)

	ui_display.append_status("Clean output: removed %d file(s) from manifest outputs." % deleted_count, "yellow")
	_trigger_editor_reimport()


func _delete_manifest_output_artifacts(output_res_path: String) -> int:
	var deleted := 0

	if FileAccess.file_exists(output_res_path):
		var err_main := DirAccess.remove_absolute(ProjectSettings.globalize_path(output_res_path))
		if err_main == OK:
			deleted += 1

	var import_sidecar := "%s.import" % output_res_path
	if FileAccess.file_exists(import_sidecar):
		var err_import := DirAccess.remove_absolute(ProjectSettings.globalize_path(import_sidecar))
		if err_import == OK:
			deleted += 1

	return deleted


func _execute_input_run() -> void:
	var input_models := bbmodel_collector.collect_target_bbmodels(
		source_line_edit.text,
		ui_components["input_type_option"].selected == 1
	)
	if input_models.is_empty():
		ui_display.append_log("No .bbmodel inputs were found for generation.")
		return

	var effective_overrides := import_override_manager.build_effective_import_overrides()
	var base_output_dir := target_line_edit.text.strip_edges()

	var executable := BBExtPathUtils.resolve_bbext_executable(bbext_path_line_edit.text.strip_edges())
	executable = BBExtPathUtils.canonicalize_cli_path(executable)
	var common_args := args_builder.gather_common_args(ui_components)
	var args := args_builder.build_bbext_args(false, source_line_edit.text, target_line_edit.text, "", common_args)
	var command := BBExtPathUtils.build_shell_command(executable, args)

	generate_button.disabled = true
	ui_display.append_status("Starting BBExt generate (single command for all models)...", "yellow")
	ui_display.append_log("$ %s" % command)

	pending_input_models = input_models.duplicate()
	pending_effective_overrides = effective_overrides.duplicate(true)
	pending_base_output_dir = base_output_dir

	if not command_executor.start_streaming_process(command, "input_run", ui_display.append_log):
		generate_button.disabled = false
		pending_input_models = PackedStringArray()
		pending_effective_overrides = {}
		pending_base_output_dir = ""
		ui_display.append_status("Could not start input/folder execution stream.", "red")
	else:
		streamed_lines_processed = 0


## Copy Command Button Handler
func _on_copy_command_pressed() -> void:
	var executable := BBExtPathUtils.resolve_bbext_executable(bbext_path_line_edit.text.strip_edges())
	executable = BBExtPathUtils.canonicalize_cli_path(executable)
	var common_args := args_builder.gather_common_args(ui_components)
	var args := args_builder.build_bbext_args(_is_manifest_mode(), source_line_edit.text, target_line_edit.text, ui_components.get("manifest_path_line_edit", LineEdit.new()).text, common_args)
	var command := BBExtPathUtils.build_shell_command(executable, args)
	DisplayServer.clipboard_set(command)
	ui_display.append_log("Command copied to clipboard.")


## Config Button Handlers
func _on_save_config_pressed() -> void:
	var config_dict := _build_config_dictionary()
	var config_path: String = ui_components["config_path_line_edit"].text.strip_edges()
	if config_path.is_empty():
		config_path = DEFAULT_CONFIG_PATH
	config_manager.save_config(config_path, config_dict, ui_display.append_log)


func _on_load_config_pressed() -> void:
	var config_path: String = ui_components["config_path_line_edit"].text.strip_edges()
	if config_path.is_empty():
		config_path = DEFAULT_CONFIG_PATH
	if not FileAccess.file_exists(config_path):
		ui_display.append_log("Configuration file not found: %s" % config_path)
		return
	_load_config_from_path(config_path)


## Builds configuration dictionary
func _build_config_dictionary() -> Dictionary:
	return {
		"run_mode": ui_components["run_mode_option"].selected,
		"input_type": ui_components["input_type_option"].selected,
		"input": source_line_edit.text,
		"output": target_line_edit.text,
		"manifest": ui_components["manifest_path_line_edit"].text,
		"extension": args_builder._get_selected_extension(ui_components),
		"scale": ui_components["scale_spin"].value,
		"model_scale": ui_components["model_scale_spin"].value,
		"manifest_spec_input": manifest_spec_manager.manifest_spec_input_line_edit.text if manifest_spec_manager.manifest_spec_input_line_edit else "",
		"manifest_spec_path": ui_components.get("manifest_spec_path_main_line_edit", LineEdit.new()).text,
		"manifest_spec_name_by": manifest_spec_manager._get_manifest_spec_name_by(),
		"split_by_texture": ui_components["split_by_texture_toggle"].button_pressed,
		"split_by_all_declared_textures": ui_components["split_by_all_declared_textures_toggle"].button_pressed,
		"organize_by_model": ui_components["organize_by_model_toggle"].button_pressed,
		"organize_by_model_mode": args_builder._get_organize_by_model_mode(ui_components),
		"embed_textures": ui_components["embed_textures_toggle"].button_pressed,
		"export_groups_as_armature": ui_components["export_groups_as_armature_toggle"].button_pressed,
		"export_animations": ui_components["export_animations_toggle"].button_pressed,
		"overwrite": ui_components["overwrite_toggle"].button_pressed,
		"clean_output": ui_components["clean_output_toggle"].button_pressed,
		"clean_output_godot": ui_components["clean_output_godot_toggle"].button_pressed,
		"bbmodel_import_override_search_path": import_override_manager.bbmodel_import_override_search_path,
		"bbmodel_import_override_resources": import_override_manager.bbmodel_import_override_resources
	}


## Loads configuration from file
func _load_config_from_path(config_path: String) -> void:
	var config := config_manager.load_config(config_path, ui_display.append_log)
	if config.is_empty():
		return

	ui_components["run_mode_option"].selected = int(config.get("run_mode", 0))
	ui_components["input_type_option"].selected = int(config.get("input_type", 0))
	source_line_edit.text = str(config.get("input", ""))
	target_line_edit.text = str(config.get("output", ""))
	ui_components["manifest_path_line_edit"].text = str(config.get("manifest", "res://bbext.manifest.json"))
	ui_components["scale_spin"].value = float(config.get("scale", 0.0625))
	ui_components["model_scale_spin"].value = float(config.get("model_scale", 0.0625))

	manifest_spec_manager.manifest_spec_input_line_edit.text = str(config.get("manifest_spec_input", "")) if manifest_spec_manager.manifest_spec_input_line_edit else ""
	if ui_components.get("manifest_spec_path_main_line_edit"):
		ui_components["manifest_spec_path_main_line_edit"].text = str(config.get("manifest_spec_path", ""))
	if manifest_spec_manager.manifest_spec_path_line_edit:
		manifest_spec_manager.manifest_spec_path_line_edit.text = str(config.get("manifest_spec_path", ""))

	ui_components["split_by_texture_toggle"].button_pressed = bool(config.get("split_by_texture", false))
	ui_components["split_by_all_declared_textures_toggle"].button_pressed = bool(config.get("split_by_all_declared_textures", false))
	ui_components["organize_by_model_toggle"].button_pressed = bool(config.get("organize_by_model", false))
	ui_components["embed_textures_toggle"].button_pressed = bool(config.get("embed_textures", false))
	ui_components["export_groups_as_armature_toggle"].button_pressed = bool(config.get("export_groups_as_armature", false))
	ui_components["export_animations_toggle"].button_pressed = bool(config.get("export_animations", false))
	ui_components["overwrite_toggle"].button_pressed = bool(config.get("overwrite", false))
	ui_components["clean_output_toggle"].button_pressed = bool(config.get("clean_output", false))
	ui_components["clean_output_godot_toggle"].button_pressed = bool(config.get("clean_output_godot", false))

	import_override_manager.bbmodel_import_override_search_path = BBExtPathUtils.to_project_res_path(str(config.get("bbmodel_import_override_search_path", "")).strip_edges())
	import_override_manager.bbmodel_import_override_resources = BBExtOutputParser.safe_string_array(config.get("bbmodel_import_override_resources", []))

	ui_components["config_path_line_edit"].text = config_path
	ui_display.append_log("Configuration loaded from: %s" % config_path)

	_refresh_run_mode_ui()


## Handles command thread result
func _handle_command_thread_result(kind: String, result: Dictionary) -> void:
	var was_streaming := bool(result.get("was_streaming", false))
	var output_lines: Array = BBExtOutputParser.safe_array(result.get("output_lines", []))
	if not was_streaming:
		for line_variant: Variant in output_lines:
			ui_display.append_cli_output_line(str(line_variant))

	var exit_code := int(result.get("exit_code", -1))
	var json_data := result.get("json_data", null)
	streamed_lines_processed = 0

	if kind == "manifest_run":
		if exit_code == 0 and typeof(json_data) == TYPE_DICTIONARY:
			ui_display.display_json_result(json_data)
			var metadata_result_manifest := _apply_metadata_from_json_result(json_data as Dictionary, false, true)
			var import_files_manifest := int(metadata_result_manifest.get("import_files", 0))
			var reimport_sources_manifest := BBExtOutputParser.safe_string_array(metadata_result_manifest.get("reimport_sources", PackedStringArray()))
			var deferred_material_tasks_manifest := BBExtOutputParser.safe_array(metadata_result_manifest.get("deferred_material_tasks", []))
			if import_files_manifest > 0:
				ui_display.append_status("Applied import metadata to %d file(s)." % import_files_manifest, "green")
			ui_display.append_status("BBExt manifest run finished successfully.", "green")
			if not _queue_material_updates_after_second_reimport(deferred_material_tasks_manifest, reimport_sources_manifest):
				_trigger_editor_reimport(reimport_sources_manifest)
		else:
			if typeof(json_data) == TYPE_DICTIONARY:
				ui_display.display_json_result(json_data)
			else:
				ui_display.append_status("Error: Could not parse BBExt JSON output. Check the CLI output above.", "red")
			ui_display.append_status("BBExt manifest run failed.", "red")
		generate_button.disabled = false
		return

	if kind == "input_run":
		var successful_models := BBExtOutputParser.extract_successful_models_from_json(json_data if typeof(json_data) == TYPE_DICTIONARY else {})

		if successful_models.is_empty() and exit_code == 0:
			successful_models = pending_input_models.duplicate()

		for bbmodel_path: String in successful_models:
			var override_config := import_override_manager.find_override_for_bbmodel(bbmodel_path, pending_effective_overrides)
			var override_output_dir := import_override_manager._resolve_override_output_dir(str(override_config.get("output_dir", "")).strip_edges(), pending_base_output_dir)
			file_operations.move_generated_files_to_override_output(bbmodel_path, pending_base_output_dir, override_output_dir, args_builder._get_selected_extension(ui_components), ui_components["overwrite_toggle"].button_pressed, ui_display.append_log)

		var metadata_result_input := {}
		if typeof(json_data) == TYPE_DICTIONARY:
			metadata_result_input = _apply_metadata_from_json_result(json_data as Dictionary, true, true)

		if successful_models.size() > 0:
			var import_files_input := int(metadata_result_input.get("import_files", 0))
			var reimport_sources_input := BBExtOutputParser.safe_string_array(metadata_result_input.get("reimport_sources", PackedStringArray()))
			var deferred_material_tasks_input := BBExtOutputParser.safe_array(metadata_result_input.get("deferred_material_tasks", []))
			if import_files_input > 0:
				ui_display.append_status("Applied import metadata to %d file(s)." % import_files_input, "green")
			ui_display.append_status("BBExt generate finished successfully for %d model(s)." % successful_models.size(), "green")
			if not _queue_material_updates_after_second_reimport(deferred_material_tasks_input, reimport_sources_input):
				_trigger_editor_reimport(reimport_sources_input)
		else:
			ui_display.append_status("BBExt generate failed for all selected models.", "red")

		pending_input_models = PackedStringArray()
		pending_effective_overrides = {}
		pending_base_output_dir = ""
		generate_button.disabled = false


## Applies metadata from BBExt JSON correct entries to generated imports and GLTF materials
func _apply_metadata_from_json_result(json_data: Dictionary, is_input_run: bool, defer_gltf_material_updates: bool = false) -> Dictionary:
	var import_applied_count := 0
	var gltf_applied_count := 0
	var material_property_update_count := 0
	var visited_imports := {}
	var visited_gltf := {}
	var reimport_sources := PackedStringArray()
	var deferred_material_tasks := []
	var correct_list: Array = BBExtOutputParser.safe_array(json_data.get("correct", []))

	for item_variant: Variant in correct_list:
		var item: Dictionary = BBExtOutputParser.safe_dictionary(item_variant)
		var metadata := BBExtOutputParser.safe_dictionary(item.get("metadata", {}))
		if metadata.is_empty():
			continue

		var metadata_sections := _split_metadata_sections(metadata)
		var scene_metadata := BBExtOutputParser.safe_dictionary(metadata_sections.get("scene", {}))
		var material_metadata := BBExtOutputParser.safe_dictionary(metadata_sections.get("material", {}))
		var extracted_texture_metadata := BBExtOutputParser.safe_dictionary(metadata_sections.get("texture", {}))
		var material_allows_missing_keys := bool(metadata_sections.get("material_allows_missing_keys", false))

		var model_path := BBExtPathUtils.to_project_res_path(str(item.get("model", "")).strip_edges())
		var exported_files: Array = BBExtOutputParser.safe_array(item.get("exported", []))
		for exported_file_variant: Variant in exported_files:
			var exported_file_raw := str(exported_file_variant).strip_edges()
			if exported_file_raw.is_empty():
				continue

			var exported_res_path := BBExtPathUtils.to_project_res_path(exported_file_raw)
			if exported_res_path.get_extension().to_lower() == "gltf" and not visited_gltf.has(exported_res_path):
				if defer_gltf_material_updates and not material_metadata.is_empty():
					deferred_material_tasks.append({
						"gltf_res_path": exported_res_path,
						"metadata": material_metadata.duplicate(true),
						"allows_missing_keys": material_allows_missing_keys
					})
				elif not material_metadata.is_empty():
					var gltf_result := _apply_metadata_to_gltf_materials_if_exist(exported_res_path, material_metadata, material_allows_missing_keys)
					if bool(gltf_result.get("updated", false)):
						gltf_applied_count += 1
						material_property_update_count += int(gltf_result.get("property_updates", 0))
						if not reimport_sources.has(exported_res_path):
							reimport_sources.append(exported_res_path)

				if not extracted_texture_metadata.is_empty():
					var extracted_texture_result := _apply_metadata_to_gltf_extracted_texture_imports_if_exist(exported_res_path, extracted_texture_metadata)
					import_applied_count += int(extracted_texture_result.get("import_files", 0))
					for import_file_path: String in BBExtOutputParser.safe_string_array(extracted_texture_result.get("import_file_paths", PackedStringArray())):
						visited_imports[import_file_path] = true
					for source_path: String in BBExtOutputParser.safe_string_array(extracted_texture_result.get("reimport_sources", PackedStringArray())):
						if not reimport_sources.has(source_path):
							reimport_sources.append(source_path)
				visited_gltf[exported_res_path] = true

			var import_file_path := _resolve_metadata_import_file_path(exported_res_path, model_path, is_input_run)
			if import_file_path.is_empty():
				continue
			if visited_imports.has(import_file_path):
				continue
			if scene_metadata.is_empty():
				continue

			var source_file := import_override_manager.apply_metadata_to_import_file(import_file_path, scene_metadata, ui_display.append_log)
			if source_file.is_empty():
				continue

			visited_imports[import_file_path] = true
			import_applied_count += 1
			if not reimport_sources.has(source_file):
				reimport_sources.append(source_file)

	return {
		"import_files": import_applied_count,
		"gltf_files": gltf_applied_count,
		"material_properties": material_property_update_count,
		"reimport_sources": reimport_sources,
		"deferred_material_tasks": deferred_material_tasks
	}


## Splits BBExt metadata into scene import params, GLTF material params and extracted texture import params
func _split_metadata_sections(metadata: Dictionary) -> Dictionary:
	if metadata.is_empty():
		return {"scene": {}, "material": {}, "texture": {}}

	var has_material_selector := false
	for metadata_key_variant: Variant in metadata.keys():
		var metadata_key := str(metadata_key_variant).strip_edges()
		if not metadata_key.begins_with("material_"):
			continue
		if typeof(metadata.get(metadata_key_variant)) != TYPE_DICTIONARY:
			continue
		has_material_selector = true
		break

	var has_grouped_metadata := typeof(metadata.get("scene", null)) == TYPE_DICTIONARY \
		or typeof(metadata.get("material", null)) == TYPE_DICTIONARY \
		or typeof(metadata.get("texture", null)) == TYPE_DICTIONARY \
		or has_material_selector

	if has_grouped_metadata:
		return {
			"scene": _flatten_metadata_dictionary_to_params(BBExtOutputParser.safe_dictionary(metadata.get("scene", {}))),
			"material": _collect_grouped_material_metadata(metadata),
			"texture": _normalize_texture_import_metadata(BBExtOutputParser.safe_dictionary(metadata.get("texture", {}))),
			"material_allows_missing_keys": true
		}

	return {
		"scene": metadata.duplicate(true),
		"material": metadata.duplicate(true),
		"texture": _get_extracted_texture_import_metadata(metadata),
		"material_allows_missing_keys": false
	}


## Collects grouped GLTF material metadata, including material_N selectors at root level.
func _collect_grouped_material_metadata(metadata: Dictionary) -> Dictionary:
	var material_metadata := BBExtOutputParser.safe_dictionary(metadata.get("material", {})).duplicate(true)

	for metadata_key_variant: Variant in metadata.keys():
		var metadata_key := str(metadata_key_variant).strip_edges()
		if not metadata_key.begins_with("material_"):
			continue

		var selector_value: Variant = metadata.get(metadata_key_variant)
		if typeof(selector_value) != TYPE_DICTIONARY:
			continue

		material_metadata[metadata_key] = BBExtOutputParser.safe_dictionary(selector_value).duplicate(true)

	return material_metadata


## Flattens a nested metadata dictionary into import param paths separated by '/'
func _flatten_metadata_dictionary_to_params(source_dict: Dictionary, prefix: String = "") -> Dictionary:
	var flattened := {}
	for key_variant: Variant in source_dict.keys():
		var local_key := str(key_variant).strip_edges()
		if local_key.is_empty():
			continue

		var full_key := local_key if prefix.is_empty() else "%s/%s" % [prefix, local_key]
		var local_value: Variant = source_dict.get(key_variant)
		if typeof(local_value) == TYPE_DICTIONARY:
			flattened.merge(_flatten_metadata_dictionary_to_params(BBExtOutputParser.safe_dictionary(local_value), full_key), true)
			continue
		if typeof(local_value) == TYPE_ARRAY:
			continue

		flattened[full_key] = local_value

	return flattened


## Queues GLTF material metadata to be applied only after the second reimport
func _queue_material_updates_after_second_reimport(material_tasks: Array, initial_reimport_sources: PackedStringArray) -> bool:
	var safe_tasks: Array = BBExtOutputParser.safe_array(material_tasks)
	if safe_tasks.is_empty():
		return false

	pending_material_metadata_tasks = safe_tasks.duplicate(true)
	pending_material_reimport_sources = initial_reimport_sources.duplicate()
	if pending_material_reimport_sources.is_empty():
		for task_variant: Variant in pending_material_metadata_tasks:
			var task := BBExtOutputParser.safe_dictionary(task_variant)
			var gltf_res_path := str(task.get("gltf_res_path", "")).strip_edges()
			if gltf_res_path.is_empty() or pending_material_reimport_sources.has(gltf_res_path):
				continue
			pending_material_reimport_sources.append(gltf_res_path)

	pending_material_reimport_stage = 1
	ui_display.append_log("Queued GLTF material metadata update after the second reimport cycle.")
	_trigger_editor_reimport(pending_material_reimport_sources)
	return true


## Applies queued GLTF material updates and reports what needs reimport
func _apply_pending_material_metadata_updates() -> Dictionary:
	if pending_material_metadata_tasks.is_empty():
		return {"gltf_files": 0, "material_properties": 0, "reimport_sources": PackedStringArray()}

	var gltf_applied_count := 0
	var material_property_update_count := 0
	var reimport_sources := PackedStringArray()

	for task_variant: Variant in pending_material_metadata_tasks:
		var task := BBExtOutputParser.safe_dictionary(task_variant)
		var gltf_res_path := str(task.get("gltf_res_path", "")).strip_edges()
		if gltf_res_path.is_empty():
			continue

		var metadata := BBExtOutputParser.safe_dictionary(task.get("metadata", {}))
		var allows_missing_keys := bool(task.get("allows_missing_keys", false))
		var gltf_result := _apply_metadata_to_gltf_materials_if_exist(gltf_res_path, metadata, allows_missing_keys)
		if not bool(gltf_result.get("updated", false)):
			continue

		gltf_applied_count += 1
		material_property_update_count += int(gltf_result.get("property_updates", 0))
		if not reimport_sources.has(gltf_res_path):
			reimport_sources.append(gltf_res_path)

	return {
		"gltf_files": gltf_applied_count,
		"material_properties": material_property_update_count,
		"reimport_sources": reimport_sources
	}


## Handles editor reimport completion to run staged GLTF material updates
func _on_editor_resources_reimported(_resources: PackedStringArray) -> void:
	if pending_material_reimport_stage <= 0:
		return

	if pending_material_reimport_stage == 1:
		pending_material_reimport_stage = 2
		ui_display.append_log("First reimport finished; running second reimport before applying GLTF material metadata.")
		_trigger_editor_reimport(pending_material_reimport_sources)
		return

	if pending_material_reimport_stage == 2:
		var metadata_result := _apply_pending_material_metadata_updates()
		var gltf_files := int(metadata_result.get("gltf_files", 0))
		var material_props := int(metadata_result.get("material_properties", 0))
		var reimport_sources := BBExtOutputParser.safe_string_array(metadata_result.get("reimport_sources", PackedStringArray()))

		if gltf_files <= 0:
			ui_display.append_log("Second reimport finished, but no GLTF material property changes were necessary.")
			_clear_pending_material_reimport_state()
			return

		ui_display.append_status("Applied GLTF material metadata to %d file(s), %d property update(s)." % [gltf_files, material_props], "green")
		pending_material_reimport_stage = 3
		ui_display.append_log("Running a third reimport after GLTF material metadata updates.")
		_trigger_editor_reimport(reimport_sources)
		return

	if pending_material_reimport_stage == 3:
		ui_display.append_log("Third reimport finished after GLTF material metadata updates.")
		_clear_pending_material_reimport_state()


## Resets staged material metadata/reimport state
func _clear_pending_material_reimport_state() -> void:
	pending_material_metadata_tasks = []
	pending_material_reimport_sources = PackedStringArray()
	pending_material_reimport_stage = 0


## Connects to editor filesystem signals used by staged reimport flow
func _connect_editor_filesystem_signals() -> void:
	var filesystem := _get_editor_filesystem()
	if filesystem == null:
		return

	if filesystem.has_signal("resources_reimported") and not filesystem.resources_reimported.is_connected(_on_editor_resources_reimported):
		filesystem.resources_reimported.connect(_on_editor_resources_reimported)


## Disconnects editor filesystem signals
func _disconnect_editor_filesystem_signals() -> void:
	var filesystem := _get_editor_filesystem()
	if filesystem == null:
		return

	if filesystem.has_signal("resources_reimported") and filesystem.resources_reimported.is_connected(_on_editor_resources_reimported):
		filesystem.resources_reimported.disconnect(_on_editor_resources_reimported)


## Gets editor filesystem safely
func _get_editor_filesystem() -> EditorFileSystem:
	if not Engine.is_editor_hint():
		return null

	if not EditorInterface.has_method("get_resource_filesystem"):
		return null

	return EditorInterface.get_resource_filesystem()


## Extracts metadata intended for texture imports generated by GLTF material extraction
func _get_extracted_texture_import_metadata(metadata: Dictionary) -> Dictionary:
	return _normalize_texture_import_metadata(BBExtOutputParser.safe_dictionary(metadata.get("texture", {})))


## Normalizes extracted texture import metadata into Godot import params
func _normalize_texture_import_metadata(raw_texture_import_metadata: Dictionary) -> Dictionary:
	if raw_texture_import_metadata.is_empty():
		return {}

	var flattened_texture_metadata := _flatten_metadata_dictionary_to_params(raw_texture_import_metadata)
	var texture_import_metadata := {}
	for key_variant: Variant in flattened_texture_metadata.keys():
		var key := str(key_variant).strip_edges()
		if key.is_empty():
			continue

		var value: Variant = flattened_texture_metadata.get(key_variant)
		if key == "vram_uncompressed":
			if _is_metadata_truthy(value):
				texture_import_metadata["compress/mode"] = 3
			continue

		var value_type := typeof(value)
		if value_type == TYPE_DICTIONARY or value_type == TYPE_ARRAY:
			continue

		texture_import_metadata[key] = value

	return texture_import_metadata


## Applies import metadata to texture files referenced by a GLTF images array
func _apply_metadata_to_gltf_extracted_texture_imports_if_exist(gltf_res_path: String, texture_import_metadata: Dictionary) -> Dictionary:
	if texture_import_metadata.is_empty() or not FileAccess.file_exists(gltf_res_path):
		return {"import_files": 0, "import_file_paths": PackedStringArray(), "reimport_sources": PackedStringArray()}

	var gltf_text := FileAccess.get_file_as_string(gltf_res_path)
	if gltf_text.is_empty():
		return {"import_files": 0, "import_file_paths": PackedStringArray(), "reimport_sources": PackedStringArray()}

	var parsed_gltf: Variant = JSON.parse_string(gltf_text)
	if typeof(parsed_gltf) != TYPE_DICTIONARY:
		return {"import_files": 0, "import_file_paths": PackedStringArray(), "reimport_sources": PackedStringArray()}

	var gltf_dict := parsed_gltf as Dictionary
	var images := BBExtOutputParser.safe_array(gltf_dict.get("images", []))
	if images.is_empty():
		return {"import_files": 0, "import_file_paths": PackedStringArray(), "reimport_sources": PackedStringArray()}

	var import_files := 0
	var import_file_paths := PackedStringArray()
	var reimport_sources := PackedStringArray()

	for image_idx: int in range(images.size()):
		var image_variant: Variant = images[image_idx]
		var image_dict := BBExtOutputParser.safe_dictionary(image_variant)
		var image_uri := str(image_dict.get("uri", "")).strip_edges()

		var image_res_path := ""
		if image_uri.begins_with("data:"):
			image_res_path = _resolve_gltf_embedded_image_extracted_res_path(gltf_res_path, image_idx, image_dict)
		else:
			image_res_path = _resolve_gltf_image_res_path(gltf_res_path, image_uri)

		if image_res_path.is_empty():
			continue

		var import_file_path := "%s.import" % image_res_path
		if not FileAccess.file_exists(import_file_path):
			continue
		if import_file_paths.has(import_file_path):
			continue

		var source_file := import_override_manager.apply_metadata_to_import_file(import_file_path, texture_import_metadata, ui_display.append_log)
		if source_file.is_empty():
			continue

		import_files += 1
		import_file_paths.append(import_file_path)
		if not reimport_sources.has(source_file):
			reimport_sources.append(source_file)

	return {
		"import_files": import_files,
		"import_file_paths": import_file_paths,
		"reimport_sources": reimport_sources
	}


## Resolves a GLTF image URI to a project resource path
func _resolve_gltf_image_res_path(gltf_res_path: String, image_uri: String) -> String:
	var normalized_uri := image_uri.strip_edges().replace("\\", "/")
	if normalized_uri.is_empty():
		return ""
	if normalized_uri.begins_with("res://") or normalized_uri.begins_with("user://"):
		return BBExtPathUtils.to_project_res_path(normalized_uri)
	if normalized_uri.contains("://"):
		return ""

	return gltf_res_path.get_base_dir().path_join(normalized_uri).simplify_path()


## Resolves expected extracted texture path for embedded (data URI) glTF images
func _resolve_gltf_embedded_image_extracted_res_path(gltf_res_path: String, image_idx: int, image_dict: Dictionary) -> String:
	if image_idx < 0:
		return ""

	var file_ext := _guess_gltf_image_extension(image_dict)
	var texture_file_name := "%s_%d.%s" % [gltf_res_path.get_file().get_basename(), image_idx, file_ext]
	return gltf_res_path.get_base_dir().path_join(texture_file_name).simplify_path()


## Guesses image extension from glTF image metadata for embedded images
func _guess_gltf_image_extension(image_dict: Dictionary) -> String:
	var mime_type := str(image_dict.get("mimeType", "")).strip_edges().to_lower()
	if mime_type == "image/jpeg":
		return "jpg"
	if mime_type == "image/webp":
		return "webp"
	if mime_type == "image/ktx2":
		return "ktx2"
	if mime_type == "image/png":
		return "png"

	return "png"


## Interprets metadata helper values such as true/1/yes/on
func _is_metadata_truthy(value: Variant) -> bool:
	match typeof(value):
		TYPE_BOOL:
			return bool(value)
		TYPE_INT, TYPE_FLOAT:
			return float(value) != 0.0
		TYPE_STRING:
			var normalized := str(value).strip_edges().to_lower()
			return normalized == "1" or normalized == "true" or normalized == "yes" or normalized == "on"
		_:
			return false


## Applies metadata to GLTF material properties. Grouped material metadata may add missing final keys.
func _apply_metadata_to_gltf_materials_if_exist(gltf_res_path: String, metadata: Dictionary, allows_missing_keys: bool = false) -> Dictionary:
	if metadata.is_empty() or not FileAccess.file_exists(gltf_res_path):
		return {"updated": false, "property_updates": 0}

	var gltf_text := FileAccess.get_file_as_string(gltf_res_path)
	if gltf_text.is_empty():
		return {"updated": false, "property_updates": 0}

	var parsed_gltf: Variant = JSON.parse_string(gltf_text)
	if typeof(parsed_gltf) != TYPE_DICTIONARY:
		ui_display.append_log("Skipped GLTF metadata update (invalid JSON): %s" % gltf_res_path)
		return {"updated": false, "property_updates": 0}

	var gltf_dict := parsed_gltf as Dictionary
	var materials: Array = BBExtOutputParser.safe_array(gltf_dict.get("materials", []))
	if materials.is_empty():
		return {"updated": false, "property_updates": 0}

	var updated := false
	var property_updates := 0

	# First, apply material_N selectors (for example material_0, material_1, ...).
	for metadata_key_variant: Variant in metadata.keys():
		var metadata_key := str(metadata_key_variant).strip_edges()
		if not metadata_key.begins_with("material_"):
			continue

		var selector_value: Variant = metadata.get(metadata_key_variant)
		if typeof(selector_value) != TYPE_DICTIONARY:
			continue

		var material_idx_text := metadata_key.trim_prefix("material_")
		if not material_idx_text.is_valid_int():
			continue

		var material_idx := int(material_idx_text)
		if material_idx < 0 or material_idx >= materials.size():
			continue
		if typeof(materials[material_idx]) != TYPE_DICTIONARY:
			continue

		var material_dict := materials[material_idx] as Dictionary
		var selector_updates := _apply_metadata_entries_to_material_if_exist(material_dict, BBExtOutputParser.safe_dictionary(selector_value), "", allows_missing_keys)
		if _sync_gltf_alpha_mode_with_transparency(material_dict):
			selector_updates += 1
		if selector_updates > 0:
			updated = true
			property_updates += selector_updates

	# Then, apply global metadata keys to all materials.
	for material_idx: int in range(materials.size()):
		if typeof(materials[material_idx]) != TYPE_DICTIONARY:
			continue

		var material_dict := materials[material_idx] as Dictionary
		for metadata_key_variant: Variant in metadata.keys():
			var metadata_key := str(metadata_key_variant).strip_edges()
			if metadata_key.is_empty():
				continue
			if metadata_key.begins_with("material_"):
				continue

			var metadata_value: Variant = metadata.get(metadata_key_variant)
			if typeof(metadata_value) == TYPE_DICTIONARY or typeof(metadata_value) == TYPE_ARRAY:
				continue

			if _set_dictionary_value_if_path_exists(material_dict, metadata_key, metadata_value, allows_missing_keys):
				updated = true
				property_updates += 1

		if _sync_gltf_alpha_mode_with_transparency(material_dict):
			updated = true
			property_updates += 1

	if not updated:
		return {"updated": false, "property_updates": 0}

	gltf_dict["materials"] = materials
	var file := FileAccess.open(gltf_res_path, FileAccess.WRITE)
	if file == null:
		ui_display.append_log("Could not save GLTF metadata updates to: %s" % gltf_res_path)
		return {"updated": false, "property_updates": 0}

	file.store_string(JSON.stringify(gltf_dict, "\t"))
	file.close()
	ui_display.append_log("Applied GLTF material metadata: %s" % gltf_res_path)
	return {"updated": true, "property_updates": property_updates}


## Applies flat or nested metadata entries to a single material.
func _apply_metadata_entries_to_material_if_exist(material_dict: Dictionary, material_metadata: Dictionary, prefix: String = "", allows_missing_keys: bool = false) -> int:
	var updates := 0
	for key_variant: Variant in material_metadata.keys():
		var local_key := str(key_variant).strip_edges()
		if local_key.is_empty():
			continue

		var path := local_key if prefix.is_empty() else "%s.%s" % [prefix, local_key]
		var local_value: Variant = material_metadata.get(key_variant)

		if typeof(local_value) == TYPE_DICTIONARY:
			updates += _apply_metadata_entries_to_material_if_exist(material_dict, BBExtOutputParser.safe_dictionary(local_value), path, allows_missing_keys)
			continue

		if typeof(local_value) == TYPE_ARRAY:
			continue

		if _set_dictionary_value_if_path_exists(material_dict, path, local_value, allows_missing_keys):
			updates += 1

	return updates


## Keeps glTF alphaMode/alphaCutoff aligned with Godot transparency metadata.
func _sync_gltf_alpha_mode_with_transparency(material_dict: Dictionary) -> bool:
	if not material_dict.has("transparency"):
		return false

	var transparency_raw: Variant = material_dict.get("transparency")
	var transparency_mode := -1
	match typeof(transparency_raw):
		TYPE_INT, TYPE_FLOAT:
			transparency_mode = int(round(float(transparency_raw)))
		TYPE_STRING:
			var raw_text := str(transparency_raw).strip_edges()
			if raw_text.is_valid_int():
				transparency_mode = int(raw_text)
			elif raw_text.is_valid_float():
				transparency_mode = int(round(raw_text.to_float()))

	if transparency_mode < 0:
		return false

	var changed := false
	var desired_alpha_mode := ""
	if transparency_mode == 0:
		desired_alpha_mode = "OPAQUE"
	elif transparency_mode == 1:
		desired_alpha_mode = "BLEND"
	elif transparency_mode == 2:
		desired_alpha_mode = "MASK"

	if not desired_alpha_mode.is_empty():
		var current_alpha_mode := str(material_dict.get("alphaMode", "")).strip_edges().to_upper()
		if current_alpha_mode != desired_alpha_mode:
			material_dict["alphaMode"] = desired_alpha_mode
			changed = true

	if desired_alpha_mode != "MASK" and material_dict.has("alphaCutoff"):
		material_dict.erase("alphaCutoff")
		changed = true

	return changed


## Sets a dictionary value; grouped material metadata may create a missing final key.
func _set_dictionary_value_if_path_exists(target_dict: Dictionary, raw_key_path: String, value: Variant, allows_missing_key: bool = false) -> bool:
	var key_path := raw_key_path.strip_edges()
	if key_path.is_empty():
		return false

	var path_parts := PackedStringArray()
	if key_path.contains("/"):
		path_parts = key_path.split("/", false)
	elif key_path.contains("."):
		path_parts = key_path.split(".", false)
	else:
		path_parts = PackedStringArray([key_path])

	if path_parts.is_empty():
		return false

	var current := target_dict
	for part_idx: int in range(path_parts.size() - 1):
		var part := str(path_parts[part_idx]).strip_edges()
		if part.is_empty() or not current.has(part):
			return false

		var next_value: Variant = current.get(part)
		if typeof(next_value) != TYPE_DICTIONARY:
			return false

		current = next_value as Dictionary

	var last_key := str(path_parts[path_parts.size() - 1]).strip_edges()
	if last_key.is_empty():
		return false
	if not allows_missing_key and not current.has(last_key):
		return false

	if current.has(last_key) and current.get(last_key) == value:
		return false

	current[last_key] = value
	return true


## Resolves import file path for metadata application
func _resolve_metadata_import_file_path(exported_res_path: String, model_path: String, is_input_run: bool) -> String:
	var direct_import_path := "%s.import" % exported_res_path
	if FileAccess.file_exists(direct_import_path):
		return direct_import_path

	if not is_input_run:
		return ""

	var override_config := import_override_manager.find_override_for_bbmodel(model_path, pending_effective_overrides)
	if override_config.is_empty():
		return ""

	var override_output_dir := import_override_manager._resolve_override_output_dir(str(override_config.get("output_dir", "")).strip_edges(), pending_base_output_dir)
	if override_output_dir.is_empty():
		return ""

	var relocated_file := override_output_dir.path_join(exported_res_path.get_file())
	var relocated_import_path := "%s.import" % relocated_file
	if FileAccess.file_exists(relocated_import_path):
		return relocated_import_path

	return ""


## Organize By Model Toggle Handler
func _on_organize_by_model_toggled(enabled: bool) -> void:
	ui_components["organize_by_model_mode_option"].disabled = not enabled


## BBExt Path Text Changed Handler
func _on_bbext_path_text_changed(new_text: String) -> void:
	config_manager.save_local_bbext_path(new_text)


## Triggers editor reimport
func _trigger_editor_reimport(target_sources: PackedStringArray = PackedStringArray()) -> void:
	var filesystem := _get_editor_filesystem()
	if filesystem == null:
		ui_display.append_log("Could not trigger editor refresh: resource filesystem API unavailable.")
		return

	if filesystem.is_scanning():
		ui_display.append_log("Editor scan/reimport already in progress. Skipping reimport request.")
		return

	if not target_sources.is_empty() and filesystem.has_method("reimport_files"):
		filesystem.reimport_files(target_sources)
		ui_display.append_log("Triggered targeted reimport for %d source file(s)." % target_sources.size())
		return

	filesystem.scan()
	ui_display.append_log("Triggered Godot resource scan/reimport.")
