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
			ui_display.append_status("BBExt manifest run finished successfully.", "green")
			_trigger_editor_reimport()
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

		if successful_models.size() > 0:
			ui_display.append_status("BBExt generate finished successfully for %d model(s)." % successful_models.size(), "green")
			_trigger_editor_reimport()
		else:
			ui_display.append_status("BBExt generate failed for all selected models.", "red")

		pending_input_models = PackedStringArray()
		pending_effective_overrides = {}
		pending_base_output_dir = ""
		generate_button.disabled = false


## Organize By Model Toggle Handler
func _on_organize_by_model_toggled(enabled: bool) -> void:
	ui_components["organize_by_model_mode_option"].disabled = not enabled


## BBExt Path Text Changed Handler
func _on_bbext_path_text_changed(new_text: String) -> void:
	config_manager.save_local_bbext_path(new_text)


## Triggers editor reimport
func _trigger_editor_reimport(target_sources: PackedStringArray = PackedStringArray()) -> void:
	if not Engine.is_editor_hint():
		return

	if not EditorInterface.has_method("get_resource_filesystem"):
		ui_display.append_log("Could not trigger editor refresh: resource filesystem API unavailable.")
		return

	var filesystem: EditorFileSystem = EditorInterface.get_resource_filesystem()
	if filesystem == null:
		ui_display.append_log("Could not trigger editor refresh: resource filesystem is null.")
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
