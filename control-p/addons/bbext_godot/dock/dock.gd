@tool
extends Control


const DEFAULT_CONFIG_PATH := "res://bbext_godot_config.tres"
const LEGACY_DEFAULT_CONFIG_PATH := "res://bbext_godot_config.json"
const EDITOR_SETTING_BBEXT_PATH := "bbext_godot/bbext_path"
const DEFAULT_MANIFEST_PATH := "res://bbext.manifest.json"

enum RunMode {
	INPUT,
	MANIFEST
}

enum DialogPurpose {
	NONE,
	SELECT_BBEXT_PATH,
	SELECT_INPUT,
	SELECT_OUTPUT,
	SELECT_MANIFEST,
	SELECT_CONFIG_LOAD,
	SELECT_CONFIG_SAVE,
	SELECT_MANIFEST_SPEC_INPUT,
	SELECT_MANIFEST_SPEC_OUTPUT,
	SELECT_MANIFEST_SPEC_PATH
}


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

var file_dialog: FileDialog
var current_dialog_purpose: DialogPurpose = DialogPurpose.NONE

var run_mode_option: OptionButton
var input_type_option: OptionButton
var manifest_path_line_edit: LineEdit
var manifest_find_button: Button
var manifest_spec_path_main_line_edit: LineEdit
var manifest_spec_path_main_find_button: Button
var extension_option: OptionButton
var scale_spin: SpinBox
var model_scale_spin: SpinBox

var split_by_texture_toggle: CheckBox
var split_by_all_declared_textures_toggle: CheckBox
var organize_by_model_toggle: CheckBox
var organize_by_model_mode_option: OptionButton
var embed_textures_toggle: CheckBox
var export_groups_as_armature_toggle: CheckBox
var export_animations_toggle: CheckBox
var overwrite_toggle: CheckBox
var clean_output_toggle: CheckBox
var clean_output_godot_toggle: CheckBox

var config_path_line_edit: LineEdit
var save_config_button: Button
var load_config_button: Button
var copy_command_button: Button
var manifest_spec_dialog: AcceptDialog
var manifest_spec_input_line_edit: LineEdit
var manifest_spec_path_line_edit: LineEdit
var manifest_spec_name_by_option: OptionButton
var bbmodel_import_override_resources: PackedStringArray = PackedStringArray()
var bbmodel_import_override_search_path := ""
var command_thread: Thread
var command_thread_running := false
var command_thread_kind := ""
var pending_manifest_spec_path := ""
var stream_process_running := false
var stream_process_pid := -1
var stream_process_kind := ""
var stream_log_file_path := ""
var stream_exit_file_path := ""
var stream_log_cursor := 0
var stream_pending_chunk := ""
var stream_output_lines: Array = []
var stream_pipe_thread: Thread
var pending_input_models: PackedStringArray = PackedStringArray()
var pending_effective_overrides: Dictionary = {}
var pending_base_output_dir := ""


func _ready() -> void:
	if not Engine.is_editor_hint():
		return

	_build_dynamic_ui()
	_setup_log_output()
	_setup_file_dialog()
	_setup_manifest_spec_dialog()
	_connect_signals()
	set_process(false)

	if FileAccess.file_exists(DEFAULT_CONFIG_PATH):
		_load_config(DEFAULT_CONFIG_PATH)
	elif FileAccess.file_exists(LEGACY_DEFAULT_CONFIG_PATH):
		_load_config(LEGACY_DEFAULT_CONFIG_PATH)
	else:
		_append_log("No configuration file found. Using defaults.")

	_load_local_bbext_path()


func _process(_delta: float) -> void:
	_poll_streaming_process()

	if not command_thread_running or command_thread == null:
		return

	if command_thread.is_alive():
		return

	var result_variant: Variant = command_thread.wait_to_finish()
	command_thread_running = false
	set_process(false)

	var result := _safe_dictionary(result_variant)
	_handle_command_thread_result(command_thread_kind, result)
	command_thread_kind = ""


func _exit_tree() -> void:
	_stop_streaming_process_state()

	if command_thread_running and command_thread != null:
		command_thread.wait_to_finish()
	command_thread_running = false
	command_thread = null
	command_thread_kind = ""


func _start_command_thread(command: String, kind: String) -> bool:
	if stream_process_running:
		_append_log("A BBExt command is already running. Wait for it to finish.")
		return false

	if command_thread_running:
		_append_log("A BBExt command is already running. Wait for it to finish.")
		return false

	command_thread = Thread.new()
	command_thread_kind = kind
	var start_error := command_thread.start(_thread_execute_command.bind(command))
	if start_error != OK:
		command_thread = null
		command_thread_kind = ""
		_append_log("Could not start BBExt command thread (error code: %d)." % start_error)
		return false

	command_thread_running = true
	set_process(true)
	return true


func _start_streaming_process(command: String, kind: String) -> bool:
	if stream_process_running or command_thread_running:
		_append_log("A BBExt command is already running. Wait for it to finish.")
		return false

	stream_output_lines.clear()
	stream_process_kind = kind
	stream_process_running = true
	stream_pipe_thread = Thread.new()

	var wrapped_command := "%s 2>&1 & echo __BBEXT_EXIT__%%errorlevel%%" % command
	var start_error := stream_pipe_thread.start(_thread_stream_command_with_pipe.bind(wrapped_command))
	if start_error != OK:
		_append_log("Could not start streaming BBExt process.")
		_stop_streaming_process_state()
		return false

	set_process(true)
	return true


func _poll_streaming_process() -> void:
	# Streaming via pipe pushes updates through deferred callbacks.
	return


func _thread_stream_command_with_pipe(command_with_exit_marker: String) -> void:
	if not OS.has_method("execute_with_pipe"):
		var fallback := _thread_execute_command(command_with_exit_marker)
		for line_variant: Variant in _safe_array(fallback.get("output_lines", [])):
			call_deferred("_on_stream_pipe_line", str(line_variant))
		call_deferred("_on_stream_pipe_finished", int(fallback.get("exit_code", -1)))
		return

	var process_variant: Variant = OS.call("execute_with_pipe", "cmd", PackedStringArray(["/C", command_with_exit_marker]), false)
	if typeof(process_variant) != TYPE_DICTIONARY:
		call_deferred("_on_stream_pipe_finished", -1)
		return

	var process_dict := process_variant as Dictionary
	var stdio: Variant = process_dict.get("stdio", null)
	if stdio == null:
		call_deferred("_on_stream_pipe_finished", -1)
		return

	var exit_code := -1
	while true:
		var line := str(stdio.get_line())
		if not line.is_empty():
			if line.begins_with("__BBEXT_EXIT__"):
				exit_code = int(line.trim_prefix("__BBEXT_EXIT__").strip_edges())
			else:
				call_deferred("_on_stream_pipe_line", line)

		if stdio.eof_reached():
			break

	call_deferred("_on_stream_pipe_finished", exit_code)


func _on_stream_pipe_line(line: String) -> void:
	if not stream_process_running:
		return
	var normalized := line.replace("\r", "").strip_edges()
	if normalized.is_empty():
		return
	stream_output_lines.append(normalized)
	_append_cli_output_line(normalized)


func _on_stream_pipe_finished(exit_code: int) -> void:
	if not stream_process_running:
		return

	if stream_pipe_thread != null:
		stream_pipe_thread.wait_to_finish()
		stream_pipe_thread = null

	var json_data := _parse_json_from_output_lines(stream_output_lines)
	var result := {
		"exit_code": exit_code,
		"output_lines": stream_output_lines.duplicate(),
		"json_data": json_data,
		"output_already_logged": true
	}
	var finished_kind := stream_process_kind

	_stop_streaming_process_state()
	_handle_command_thread_result(finished_kind, result)


func _stop_streaming_process_state() -> void:
	stream_process_running = false
	stream_process_pid = -1
	stream_process_kind = ""
	stream_log_cursor = 0
	stream_pending_chunk = ""
	stream_output_lines.clear()

	if stream_pipe_thread != null:
		stream_pipe_thread.wait_to_finish()
		stream_pipe_thread = null

	stream_log_file_path = ""
	stream_exit_file_path = ""

	if not command_thread_running:
		set_process(false)


func _thread_execute_command(command: String) -> Dictionary:
	var output: Array = []
	var exit_code := OS.execute("cmd", PackedStringArray(["/C", "%s 2>&1" % command]), output, false)
	var output_lines: Array = []

	if output.size() > 0:
		for line: Variant in output:
			var normalized := str(line).replace("\r\n", "\n")
			var lines := normalized.split("\n")
			for parsed_line: String in lines:
				if not parsed_line.is_empty():
					output_lines.append(parsed_line)

	var json_data := _parse_json_from_output_lines(output_lines)
	return {
		"exit_code": exit_code,
		"output_lines": output_lines,
		"json_data": json_data
	}


func _handle_command_thread_result(kind: String, result: Dictionary) -> void:
	var output_already_logged := bool(result.get("output_already_logged", false))
	if not output_already_logged:
		var output_lines: Array = _safe_array(result.get("output_lines", []))
		for line_variant: Variant in output_lines:
			_append_cli_output_line(str(line_variant))

	var exit_code := int(result.get("exit_code", -1))
	var json_data := result.get("json_data", null)

	if kind == "manifest_run":
		if exit_code == 0 and typeof(json_data) == TYPE_DICTIONARY:
			_display_json_result(json_data)
			_append_status("BBExt manifest run finished successfully.", "green")
			_trigger_editor_reimport()
		else:
			if typeof(json_data) == TYPE_DICTIONARY:
				_display_json_result(json_data)
			else:
				_append_status("Error: Could not parse BBExt JSON output. Check the CLI output above.", "red")
			_append_status("BBExt manifest run failed.", "red")
		generate_button.disabled = false
		return

	if kind == "manifest_spec_generate":
		if exit_code == 0:
			if typeof(json_data) == TYPE_DICTIONARY:
				_display_json_result(json_data)
			manifest_path_line_edit.text = _to_project_res_path(pending_manifest_spec_path)
			if manifest_spec_path_main_line_edit != null:
				manifest_spec_path_main_line_edit.text = _to_project_res_path(pending_manifest_spec_path)
			_append_status("Manifest/spec generated successfully.", "green")
			manifest_spec_dialog.hide()
		else:
			if typeof(json_data) == TYPE_DICTIONARY:
				_display_json_result(json_data)
			_append_status("Manifest/spec generation failed.", "red")

		if manifest_spec_dialog != null:
			manifest_spec_dialog.get_ok_button().disabled = false
		pending_manifest_spec_path = ""
		return

	if kind == "input_run":
		var successful_models := PackedStringArray()
		if typeof(json_data) == TYPE_DICTIONARY:
			_display_json_result(json_data)
			successful_models = _extract_successful_models_from_json(json_data)

		if successful_models.is_empty() and exit_code == 0:
			successful_models = pending_input_models.duplicate()

		for bbmodel_path: String in successful_models:
			var override_config := _find_override_for_bbmodel(bbmodel_path, pending_effective_overrides)
			var override_output_dir := _resolve_override_output_dir(str(override_config.get("output_dir", "")).strip_edges(), pending_base_output_dir)
			_move_generated_files_to_override_output(bbmodel_path, pending_base_output_dir, override_output_dir)

		if successful_models.size() > 0:
			_append_status("BBExt generate finished successfully for %d model(s)." % successful_models.size(), "green")
			var changed_import_sources := _apply_configured_import_overrides()
			_trigger_editor_reimport(changed_import_sources)
		else:
			_append_status("BBExt generate failed for all selected models.", "red")

		pending_input_models = PackedStringArray()
		pending_effective_overrides = {}
		pending_base_output_dir = ""
		generate_button.disabled = false


func _build_dynamic_ui() -> void:
	clear_log_button.pressed.connect(log_rich_label.clear)

	run_mode_option = OptionButton.new()
	run_mode_option.add_item("Input/Folder mode")
	run_mode_option.add_item("Manifest mode")
	run_mode_option.selected = RunMode.INPUT
	_add_labeled_row("Run Mode", run_mode_option)

	input_type_option = OptionButton.new()
	input_type_option.add_item("Folder (recommended)")
	input_type_option.add_item("File .bbmodel")
	input_type_option.selected = 0
	_add_labeled_row("Input Type", input_type_option)

	var manifest_row := _create_line_edit_button_row("Manifest", "Manifest .json", "Find")
	manifest_path_line_edit = manifest_row["line_edit"]
	manifest_path_line_edit.text = DEFAULT_MANIFEST_PATH
	manifest_find_button = manifest_row["button"]
	manifest_row["container"].visible = false

	var manifest_spec_row := _create_line_edit_button_row("Manifest/Spec Path", "Manifest/Spec .json", "Find")
	manifest_spec_path_main_line_edit = manifest_spec_row["line_edit"]
	manifest_spec_path_main_line_edit.text = DEFAULT_MANIFEST_PATH
	manifest_spec_path_main_find_button = manifest_spec_row["button"]

	extension_option = OptionButton.new()
	extension_option.add_item("obj")
	extension_option.add_item("gltf")
	extension_option.add_item("gltf-three")
	extension_option.add_item("fbx")
	extension_option.selected = 1
	_add_labeled_row("Extension", extension_option)

	scale_spin = _create_scale_spinbox(0.0625)
	_add_labeled_row("Scale (--scale)", scale_spin)

	model_scale_spin = _create_scale_spinbox(0.0625)
	_add_labeled_row("Model Scale (--model-scale)", model_scale_spin)

	split_by_texture_toggle = _add_toggle("--split-by-texture")
	split_by_all_declared_textures_toggle = _add_toggle("--split-by-all-declared-textures")
	organize_by_model_toggle = _add_toggle("--organize-by-model")
	organize_by_model_mode_option = OptionButton.new()
	organize_by_model_mode_option.add_item("file-name")
	organize_by_model_mode_option.add_item("model-id")
	organize_by_model_mode_option.selected = 0
	organize_by_model_mode_option.disabled = true
	_add_labeled_row("Organize by model mode", organize_by_model_mode_option)
	embed_textures_toggle = _add_toggle("--embed-textures")
	export_groups_as_armature_toggle = _add_toggle("--export-groups-as-armature")
	export_animations_toggle = _add_toggle("--export-animations")
	overwrite_toggle = _add_toggle("--overwrite")
	clean_output_toggle = _add_toggle("--clean-output")
	clean_output_godot_toggle = _add_toggle("--clean-output-godot")

	var config_hbox := HBoxContainer.new()
	config_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var config_label := Label.new()
	config_label.text = "Config File"
	config_hbox.add_child(config_label)

	config_path_line_edit = LineEdit.new()
	config_path_line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	config_path_line_edit.placeholder_text = DEFAULT_CONFIG_PATH
	config_path_line_edit.text = DEFAULT_CONFIG_PATH
	config_hbox.add_child(config_path_line_edit)

	save_config_button = Button.new()
	save_config_button.text = "Save"
	config_hbox.add_child(save_config_button)

	load_config_button = Button.new()
	load_config_button.text = "Load"
	config_hbox.add_child(load_config_button)

	root_vbox.add_child(config_hbox)
	root_vbox.move_child(config_hbox, root_vbox.get_child_count() - 1)

	copy_command_button = Button.new()
	copy_command_button.text = "Copy Command"
	copy_command_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(copy_command_button)

	# Keep the main action button at the end of the form.
	root_vbox.move_child(generate_button, root_vbox.get_child_count() - 1)
	_refresh_run_mode_ui()


func _setup_log_output() -> void:
	log_rich_label.bbcode_enabled = true
	log_rich_label.clear()


func _setup_file_dialog() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	add_child(file_dialog)


func _setup_manifest_spec_dialog() -> void:
	if manifest_spec_dialog != null:
		return

	manifest_spec_dialog = AcceptDialog.new()
	manifest_spec_dialog.ok_button_text = "Generate"
	manifest_spec_dialog.add_cancel_button("Cancel")
	manifest_spec_dialog.min_size = Vector2i(760, 320)
	add_child(manifest_spec_dialog)
	manifest_spec_dialog.canceled.connect(_on_manifest_spec_dialog_cancel_pressed)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	manifest_spec_dialog.add_child(content)

	var title_label := Label.new()
	title_label.text = "Generate Manifest/Spec"
	content.add_child(title_label)

	var dialog_text_label := Label.new()
	dialog_text_label.text = "Generate a manifest by scanning .bbmodel files recursively."
	content.add_child(dialog_text_label)

	var input_row := _create_dialog_line_edit_button_row(content, "Input Folder", "res://models", "Find")
	manifest_spec_input_line_edit = input_row["line_edit"]
	input_row["button"].pressed.connect(_on_manifest_spec_input_find_pressed)

	var manifest_row := _create_dialog_line_edit_button_row(content, "Manifest Path", DEFAULT_MANIFEST_PATH, "Find")
	manifest_spec_path_line_edit = manifest_row["line_edit"]
	manifest_spec_path_line_edit.text = manifest_spec_path_main_line_edit.text
	manifest_row["button"].pressed.connect(_on_manifest_spec_path_find_pressed)

	manifest_spec_name_by_option = OptionButton.new()
	manifest_spec_name_by_option.add_item("file-name")
	manifest_spec_name_by_option.add_item("model-id")
	manifest_spec_name_by_option.selected = 0
	_add_dialog_labeled_row(content, "Manifest Name By", manifest_spec_name_by_option)

	manifest_spec_dialog.confirmed.connect(_on_manifest_spec_dialog_confirmed)


func _connect_signals() -> void:
	bbext_path_find_button.pressed.connect(_on_bbext_find_pressed)
	bbext_path_line_edit.text_changed.connect(_on_bbext_path_text_changed)
	run_mode_option.item_selected.connect(_on_run_mode_selected)
	organize_by_model_toggle.toggled.connect(_on_organize_by_model_toggled)
	source_find_button.pressed.connect(_on_source_find_pressed)
	target_find_button.pressed.connect(_on_target_find_pressed)
	manifest_spec_path_main_find_button.pressed.connect(_on_manifest_spec_path_find_pressed)
	manifest_find_button.pressed.connect(_on_manifest_find_pressed)

	generate_button.pressed.connect(_on_generate_pressed)
	copy_command_button.pressed.connect(_on_copy_command_pressed)

	save_config_button.pressed.connect(_on_save_config_pressed)
	load_config_button.pressed.connect(_on_load_config_pressed)

	file_dialog.file_selected.connect(_on_file_dialog_file_selected)
	file_dialog.dir_selected.connect(_on_file_dialog_dir_selected)


func _add_labeled_row(label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.text = label_text
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)

	root_vbox.add_child(row)
	root_vbox.move_child(row, max(generate_button.get_index(), 0))


func _create_line_edit_button_row(label_text: String, placeholder_text: String, button_text: String) -> Dictionary:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.text = label_text
	row.add_child(label)

	var line_edit := LineEdit.new()
	line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_edit.placeholder_text = placeholder_text
	row.add_child(line_edit)

	var button := Button.new()
	button.text = button_text
	row.add_child(button)

	root_vbox.add_child(row)
	root_vbox.move_child(row, max(generate_button.get_index(), 0))

	return {
		"container": row,
		"line_edit": line_edit,
		"button": button
	}


func _create_dialog_line_edit_button_row(container: Control, label_text: String, placeholder_text: String, button_text: String) -> Dictionary:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.custom_minimum_size = Vector2(180, 0)
	label.text = label_text
	row.add_child(label)

	var line_edit := LineEdit.new()
	line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_edit.placeholder_text = placeholder_text
	row.add_child(line_edit)

	var button := Button.new()
	button.text = button_text
	row.add_child(button)

	container.add_child(row)

	return {
		"container": row,
		"line_edit": line_edit,
		"button": button
	}


func _add_dialog_labeled_row(container: Control, label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.custom_minimum_size = Vector2(180, 0)
	label.text = label_text
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)

	container.add_child(row)


func _add_toggle(label_text: String) -> CheckBox:
	var checkbox := CheckBox.new()
	checkbox.text = label_text
	root_vbox.add_child(checkbox)
	root_vbox.move_child(checkbox, max(generate_button.get_index(), 0))
	return checkbox


func _create_scale_spinbox(default_value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = 0.0001
	spin.max_value = 1000.0
	spin.step = 0.0001
	spin.value = default_value
	spin.allow_greater = true
	spin.allow_lesser = false
	return spin


func _on_bbext_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_BBEXT_PATH
	file_dialog.title = "Select bbext executable"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.exe ; Executable", "*.cmd ; CMD Script", "*.bat ; BAT Script", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


func _on_source_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_INPUT
	file_dialog.title = "Select input (file or folder)"
	if input_type_option.selected == 1:
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	else:
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray(["*.bbmodel ; Blockbench Model", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


func _on_manifest_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST
	file_dialog.title = "Select manifest JSON"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.json ; JSON", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


func _on_target_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_OUTPUT
	file_dialog.title = "Select output folder"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


func _on_manifest_spec_input_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_INPUT
	file_dialog.title = "Select input folder for manifest generation"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


func _on_manifest_spec_output_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_OUTPUT
	file_dialog.title = "Select output folder (optional)"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


func _on_manifest_spec_path_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_PATH
	file_dialog.title = "Select manifest/spec JSON"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.json ; JSON", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


func open_manifest_spec_modal() -> void:
	_ensure_manifest_spec_dialog_initialized()
	if manifest_spec_dialog == null:
		return
	if manifest_spec_path_line_edit == null:
		_append_log("Manifest/spec dialog is not initialized yet.")
		return
	if manifest_spec_path_main_line_edit != null and not manifest_spec_path_main_line_edit.text.strip_edges().is_empty():
		manifest_spec_path_line_edit.text = manifest_spec_path_main_line_edit.text
	if manifest_spec_path_line_edit.text.strip_edges().is_empty():
		manifest_spec_path_line_edit.text = DEFAULT_MANIFEST_PATH
		if manifest_spec_path_main_line_edit != null:
			manifest_spec_path_main_line_edit.text = DEFAULT_MANIFEST_PATH
	manifest_spec_dialog.popup_centered_ratio(0.5)


func _on_manifest_spec_dialog_confirmed() -> void:
	if manifest_spec_input_line_edit == null or manifest_spec_path_line_edit == null or manifest_spec_name_by_option == null:
		_append_log("Manifest/spec dialog fields are not initialized.")
		return

	var input_folder := manifest_spec_input_line_edit.text.strip_edges()
	if input_folder.is_empty():
		_append_log("Set --input folder in the manifest/spec modal.")
		return

	var manifest_path := manifest_spec_path_line_edit.text.strip_edges()
	if manifest_path.is_empty():
		manifest_path = DEFAULT_MANIFEST_PATH

	var executable := _canonicalize_cli_path(_resolve_bbext_executable(bbext_path_line_edit.text.strip_edges()))
	var args := PackedStringArray(["--generate-manifest", "--input", _canonicalize_cli_path(input_folder)])
	args.append_array(["--manifest", _canonicalize_cli_path(manifest_path)])

	if manifest_spec_name_by_option.selected >= 0:
		args.append_array(["--manifest-name-by", manifest_spec_name_by_option.get_item_text(manifest_spec_name_by_option.selected)])

	var command := _build_shell_command(executable, args)
	_append_log("$ %s" % command)
	pending_manifest_spec_path = manifest_path
	if manifest_spec_dialog != null:
		manifest_spec_dialog.get_ok_button().disabled = true

	if _start_streaming_process(command, "manifest_spec_generate"):
		_append_status("Generating manifest/spec in background...", "yellow")
	else:
		if manifest_spec_dialog != null:
			manifest_spec_dialog.get_ok_button().disabled = false
		pending_manifest_spec_path = ""


func _on_manifest_spec_dialog_cancel_pressed() -> void:
	if manifest_spec_dialog != null:
		manifest_spec_dialog.hide()


func _ensure_manifest_spec_dialog_initialized() -> void:
	if manifest_spec_dialog != null and manifest_spec_path_line_edit != null:
		return
	_setup_manifest_spec_dialog()


func _on_run_mode_selected(_index: int) -> void:
	_refresh_run_mode_ui()


func _refresh_run_mode_ui() -> void:
	var is_manifest_mode := _is_manifest_mode()

	source_line_edit.editable = not is_manifest_mode
	source_find_button.disabled = is_manifest_mode
	input_type_option.disabled = is_manifest_mode

	target_line_edit.editable = not is_manifest_mode
	target_find_button.disabled = is_manifest_mode

	manifest_path_line_edit.editable = is_manifest_mode
	manifest_find_button.disabled = not is_manifest_mode


func _is_manifest_mode() -> bool:
	if run_mode_option == null:
		return false
	return run_mode_option.selected == RunMode.MANIFEST


func _on_save_config_pressed() -> void:
	var config_path := _get_config_path()
	_save_config(config_path)


func _on_load_config_pressed() -> void:
	var config_path := _get_config_path()
	if not FileAccess.file_exists(config_path):
		_append_log("Configuration file not found: %s" % config_path)
		return
	_load_config(config_path)


func _on_generate_pressed() -> void:
	var validation_error := _validate_required_paths()
	if not validation_error.is_empty():
		_append_log(validation_error)
		return

	if _is_manifest_mode():
		var executable_manifest := _canonicalize_cli_path(_resolve_bbext_executable(bbext_path_line_edit.text.strip_edges()))
		var manifest_args := _build_bbext_args()
		var manifest_command := _build_shell_command(executable_manifest, manifest_args)

		generate_button.disabled = true
		_append_status("Starting BBExt generate in manifest mode...", "yellow")
		_append_log("$ %s" % manifest_command)

		if not _start_streaming_process(manifest_command, "manifest_run"):
			generate_button.disabled = false
			_append_status("Could not start manifest execution stream.", "red")
		return

	var input_models := _collect_target_bbmodels_from_ui()
	if input_models.is_empty():
		_append_log("No .bbmodel inputs were found for generation.")
		return

	var effective_overrides := _build_effective_import_overrides()
	var base_output_dir := target_line_edit.text.strip_edges()

	var executable := _canonicalize_cli_path(_resolve_bbext_executable(bbext_path_line_edit.text.strip_edges()))
	var args := _build_bbext_args()
	var command := _build_shell_command(executable, args)

	generate_button.disabled = true
	_append_status("Starting BBExt generate (single command for all models)...", "yellow")
	_append_log("$ %s" % command)

	pending_input_models = input_models.duplicate()
	pending_effective_overrides = effective_overrides.duplicate(true)
	pending_base_output_dir = base_output_dir

	if not _start_streaming_process(command, "input_run"):
		generate_button.disabled = false
		pending_input_models = PackedStringArray()
		pending_effective_overrides = {}
		pending_base_output_dir = ""
		_append_status("Could not start input/folder execution stream.", "red")


func _on_copy_command_pressed() -> void:
	var executable := _canonicalize_cli_path(_resolve_bbext_executable(bbext_path_line_edit.text.strip_edges()))
	var args := _build_bbext_args()
	var command := _build_shell_command(executable, args)
	DisplayServer.clipboard_set(command)
	_append_log("Command copied to clipboard.")


func _on_file_dialog_file_selected(path: String) -> void:
	match current_dialog_purpose:
		DialogPurpose.SELECT_BBEXT_PATH:
			bbext_path_line_edit.text = path
			_save_local_bbext_path(path)
		DialogPurpose.SELECT_INPUT:
			source_line_edit.text = _to_project_res_path(path)
		DialogPurpose.SELECT_MANIFEST:
			manifest_path_line_edit.text = _to_project_res_path(path)
		DialogPurpose.SELECT_MANIFEST_SPEC_PATH:
			var selected_path := _to_project_res_path(path)
			if manifest_spec_path_main_line_edit != null:
				manifest_spec_path_main_line_edit.text = selected_path
			if manifest_spec_path_line_edit != null:
				manifest_spec_path_line_edit.text = selected_path
		DialogPurpose.SELECT_CONFIG_LOAD, DialogPurpose.SELECT_CONFIG_SAVE:
			config_path_line_edit.text = path

	current_dialog_purpose = DialogPurpose.NONE


func _on_file_dialog_dir_selected(path: String) -> void:
	match current_dialog_purpose:
		DialogPurpose.SELECT_INPUT:
			source_line_edit.text = _to_project_res_path(path)
		DialogPurpose.SELECT_OUTPUT:
			target_line_edit.text = _to_project_res_path(path)
		DialogPurpose.SELECT_MANIFEST_SPEC_INPUT:
			manifest_spec_input_line_edit.text = _to_project_res_path(path)

	current_dialog_purpose = DialogPurpose.NONE


func _validate_required_paths() -> String:
	if _is_manifest_mode():
		var manifest_path := manifest_path_line_edit.text.strip_edges()
		if manifest_path.is_empty():
			return "Set --manifest before running."
		if not FileAccess.file_exists(_to_project_res_path(manifest_path)):
			return "Manifest file not found: %s" % manifest_path
		return ""

	if source_line_edit.text.strip_edges().is_empty():
		return "Set --input before running."
	if target_line_edit.text.strip_edges().is_empty():
		return "Set --output before running."
	return ""


func _build_bbext_args() -> PackedStringArray:
	if _is_manifest_mode():
		return _build_bbext_manifest_args()
	return _build_bbext_args_for_paths(source_line_edit.text.strip_edges(), target_line_edit.text.strip_edges())


func _build_bbext_manifest_args() -> PackedStringArray:
	var args := PackedStringArray()
	args.append_array(["--manifest", _canonicalize_cli_path(manifest_path_line_edit.text.strip_edges())])

	_append_common_export_args(args)
	return args


func _build_bbext_args_for_paths(input_path: String, output_path: String) -> PackedStringArray:
	var args := PackedStringArray()
	if not _is_manifest_mode():
		args.append_array(["--input", _canonicalize_cli_path(input_path)])
		args.append_array(["--output", _canonicalize_cli_path(output_path)])
	_append_common_export_args(args)
	return args


func _append_common_export_args(args: PackedStringArray) -> void:
	args.append_array(["--ext", _get_selected_extension()])
	args.append_array(["--scale", _float_to_arg(scale_spin.value)])
	args.append_array(["--model-scale", _float_to_arg(model_scale_spin.value)])

	if split_by_texture_toggle.button_pressed:
		args.append("--split-by-texture")
	if split_by_all_declared_textures_toggle.button_pressed:
		args.append("--split-by-all-declared-textures")
	if organize_by_model_toggle.button_pressed:
		args.append("--organize-by-model")
		args.append(_get_organize_by_model_mode())
	if embed_textures_toggle.button_pressed:
		args.append("--embed-textures")
	if export_groups_as_armature_toggle.button_pressed:
		args.append("--export-groups-as-armature")
	if export_animations_toggle.button_pressed:
		args.append("--export-animations")
	if overwrite_toggle.button_pressed:
		args.append("--overwrite")
	if clean_output_toggle.button_pressed:
		args.append("--clean-output")
	if clean_output_godot_toggle.button_pressed:
		args.append("--clean-output-godot")
	args.append("--json")


func _move_generated_files_to_override_output(bbmodel_path: String, base_output_dir: String, override_output_dir: String) -> void:
	var normalized_base := _to_project_res_path(base_output_dir.strip_edges())
	var normalized_target := _to_project_res_path(override_output_dir.strip_edges())
	if normalized_base == normalized_target:
		return

	var target_absolute := ProjectSettings.globalize_path(normalized_target)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(target_absolute)
	if mkdir_error != OK:
		_append_log("Could not create override output directory: %s" % normalized_target)
		return

	var source_model_file := _find_generated_model_file(bbmodel_path, normalized_base)
	if source_model_file.is_empty():
		_append_log("Could not find generated file to move for: %s" % bbmodel_path)
		return

	var target_model_file := normalized_target.path_join(source_model_file.get_file())
	if _move_file(source_model_file, target_model_file):
		var source_import_file := "%s.import" % source_model_file
		if FileAccess.file_exists(source_import_file):
			_move_file(source_import_file, "%s.import" % target_model_file)
		_append_log("Moved generated model to override output: %s" % target_model_file)


func _find_generated_model_file(bbmodel_path: String, output_base: String) -> String:
	var extension := _get_selected_extension()
	var model_name := bbmodel_path.get_file().get_basename()
	var candidates := PackedStringArray([
		"%s/%s.%s" % [output_base.trim_suffix("/"), model_name, extension],
		"%s/%s/%s.%s" % [output_base.trim_suffix("/"), model_name, model_name, extension]
	])

	for candidate: String in candidates:
		var normalized_candidate := _to_project_res_path(candidate.replace("\\", "/"))
		if FileAccess.file_exists(normalized_candidate):
			return normalized_candidate

	return ""


func _move_file(source_path: String, target_path: String) -> bool:
	var normalized_source := _to_project_res_path(source_path)
	var normalized_target := _to_project_res_path(target_path)
	if normalized_source == normalized_target:
		return true

	var absolute_source := ProjectSettings.globalize_path(normalized_source)
	var absolute_target := ProjectSettings.globalize_path(normalized_target)

	var absolute_target_parent := normalized_target.get_base_dir()
	if not absolute_target_parent.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(absolute_target_parent))

	if FileAccess.file_exists(normalized_target):
		if not overwrite_toggle.button_pressed:
			_append_log("Target file already exists and overwrite is disabled: %s" % normalized_target)
			return false
		var remove_error := DirAccess.remove_absolute(absolute_target)
		if remove_error != OK:
			_append_log("Could not remove existing target file: %s" % normalized_target)
			return false

	var rename_error := DirAccess.rename_absolute(absolute_source, absolute_target)
	if rename_error != OK:
		_append_log("Could not move file %s -> %s" % [normalized_source, normalized_target])
		return false

	return true


func _get_selected_extension() -> String:
	if extension_option.selected < 0:
		return "gltf"
	return extension_option.get_item_text(extension_option.selected)


func _get_organize_by_model_mode() -> String:
	if organize_by_model_mode_option.selected < 0:
		return "file-name"
	return organize_by_model_mode_option.get_item_text(organize_by_model_mode_option.selected)


func _resolve_bbext_executable(raw_value: String) -> String:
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


func _float_to_arg(value: float) -> String:
	return ("%.4f" % value).rstrip("0").rstrip(".")


func _get_config_path() -> String:
	var config_path := config_path_line_edit.text.strip_edges()
	if config_path.is_empty():
		return DEFAULT_CONFIG_PATH
	return config_path


func _save_config(config_path: String) -> void:
	var config := {
		"run_mode": run_mode_option.selected,
		"input_type": input_type_option.selected,
		"input": source_line_edit.text,
		"output": target_line_edit.text,
		"manifest": manifest_path_line_edit.text,
		"extension": _get_selected_extension(),
		"scale": scale_spin.value,
		"model_scale": model_scale_spin.value,
		"manifest_spec_input": manifest_spec_input_line_edit.text,
		"manifest_spec_path": manifest_spec_path_main_line_edit.text,
		"manifest_spec_name_by": _get_manifest_spec_name_by(),
		"split_by_texture": split_by_texture_toggle.button_pressed,
		"split_by_all_declared_textures": split_by_all_declared_textures_toggle.button_pressed,
		"organize_by_model": organize_by_model_toggle.button_pressed,
		"organize_by_model_mode": _get_organize_by_model_mode(),
		"embed_textures": embed_textures_toggle.button_pressed,
		"export_groups_as_armature": export_groups_as_armature_toggle.button_pressed,
		"export_animations": export_animations_toggle.button_pressed,
		"overwrite": overwrite_toggle.button_pressed,
		"clean_output": clean_output_toggle.button_pressed,
		"clean_output_godot": clean_output_godot_toggle.button_pressed,
		"bbmodel_import_override_search_path": bbmodel_import_override_search_path,
		"bbmodel_import_override_resources": bbmodel_import_override_resources
	}

	if config_path.to_lower().ends_with(".tres"):
		var resource_script := load("res://addons/bbext_godot/resources/bbext_godot_config_resource.gd")
		if resource_script == null:
			_append_log("Could not load config resource script.")
			return

		var config_resource := Resource.new()
		config_resource.set_script(resource_script)
		for key_variant: Variant in config.keys():
			var key := str(key_variant)
			config_resource.set(key, config.get(key_variant))

		var save_error := ResourceSaver.save(config_resource, config_path)
		if save_error != OK:
			_append_log("Could not save configuration resource to: %s" % config_path)
			return

		_append_log("Configuration resource saved to: %s" % config_path)
		return

	var file := FileAccess.open(config_path, FileAccess.WRITE)
	if file == null:
		_append_log("Could not save configuration to: %s" % config_path)
		return

	file.store_string(JSON.stringify(config, "\t"))
	file.close()
	_append_log("Configuration saved to: %s" % config_path)


func _load_config(config_path: String) -> void:
	var config := {}

	if config_path.to_lower().ends_with(".tres"):
		var config_resource := load(config_path)
		if config_resource == null:
			_append_log("Could not load configuration resource: %s" % config_path)
			return

		config = {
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
	else:
		var file := FileAccess.open(config_path, FileAccess.READ)
		if file == null:
			_append_log("Could not open configuration: %s" % config_path)
			return

		var content := file.get_as_text()
		file.close()

		var parsed: Variant = JSON.parse_string(content)
		if typeof(parsed) != TYPE_DICTIONARY:
			_append_log("Invalid configuration file: %s" % config_path)
			return

		config = parsed

	run_mode_option.selected = int(config.get("run_mode", run_mode_option.selected))
	input_type_option.selected = int(config.get("input_type", input_type_option.selected))
	source_line_edit.text = str(config.get("input", source_line_edit.text))
	target_line_edit.text = str(config.get("output", target_line_edit.text))
	manifest_path_line_edit.text = str(config.get("manifest", manifest_path_line_edit.text))
	manifest_spec_input_line_edit.text = str(config.get("manifest_spec_input", manifest_spec_input_line_edit.text))
	manifest_spec_path_main_line_edit.text = str(config.get("manifest_spec_path", manifest_spec_path_main_line_edit.text))
	manifest_spec_path_line_edit.text = manifest_spec_path_main_line_edit.text

	var manifest_name_by := str(config.get("manifest_spec_name_by", _get_manifest_spec_name_by()))
	for idx: int in manifest_spec_name_by_option.item_count:
		if manifest_spec_name_by_option.get_item_text(idx) == manifest_name_by:
			manifest_spec_name_by_option.selected = idx
			break

	var extension := str(config.get("extension", _get_selected_extension()))
	for idx: int in extension_option.item_count:
		if extension_option.get_item_text(idx) == extension:
			extension_option.selected = idx
			break

	scale_spin.value = float(config.get("scale", scale_spin.value))
	model_scale_spin.value = float(config.get("model_scale", model_scale_spin.value))

	split_by_texture_toggle.button_pressed = bool(config.get("split_by_texture", false))
	split_by_all_declared_textures_toggle.button_pressed = bool(config.get("split_by_all_declared_textures", false))
	organize_by_model_toggle.button_pressed = bool(config.get("organize_by_model", false))

	var organize_mode := str(config.get("organize_by_model_mode", "file-name"))
	for idx: int in organize_by_model_mode_option.item_count:
		if organize_by_model_mode_option.get_item_text(idx) == organize_mode:
			organize_by_model_mode_option.selected = idx
			break
	organize_by_model_mode_option.disabled = not organize_by_model_toggle.button_pressed

	embed_textures_toggle.button_pressed = bool(config.get("embed_textures", false))
	export_groups_as_armature_toggle.button_pressed = bool(config.get("export_groups_as_armature", false))
	export_animations_toggle.button_pressed = bool(config.get("export_animations", false))
	overwrite_toggle.button_pressed = bool(config.get("overwrite", false))
	clean_output_toggle.button_pressed = bool(config.get("clean_output", false))
	clean_output_godot_toggle.button_pressed = bool(config.get("clean_output_godot", false))
	bbmodel_import_override_search_path = _to_project_res_path(str(config.get("bbmodel_import_override_search_path", "")).strip_edges())
	bbmodel_import_override_resources = _safe_string_array(config.get("bbmodel_import_override_resources", []))

	if not bbmodel_import_override_search_path.is_empty():
		var discovered_resources := _find_override_resources_recursive(bbmodel_import_override_search_path)
		for resource_path: String in discovered_resources:
			if not bbmodel_import_override_resources.has(resource_path):
				bbmodel_import_override_resources.append(resource_path)
		_append_log("Discovered %d import override resource(s) under: %s" % [discovered_resources.size(), bbmodel_import_override_search_path])

	config_path_line_edit.text = config_path
	_append_log("Configuration loaded from: %s" % config_path)
	if not bbmodel_import_override_resources.is_empty():
		_append_log("Loaded %d per-bbmodel import override resource(s)." % bbmodel_import_override_resources.size())

	_refresh_run_mode_ui()


func _append_log(message: String) -> void:
	if log_rich_label == null:
		return
	log_rich_label.append_text("%s\n" % _escape_bbcode(message))
	log_rich_label.scroll_to_line(log_rich_label.get_line_count())


func _append_status(message: String, color_name: String) -> void:
	if log_rich_label == null:
		return
	log_rich_label.append_text("[color=%s]%s[/color]\n" % [color_name, _escape_bbcode(message)])
	log_rich_label.scroll_to_line(log_rich_label.get_line_count())


func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]").replace("]", "[rb]")


func _get_manifest_spec_name_by() -> String:
	if manifest_spec_name_by_option == null or manifest_spec_name_by_option.selected < 0:
		return "file-name"
	return manifest_spec_name_by_option.get_item_text(manifest_spec_name_by_option.selected)


func _build_shell_command(executable: String, args: PackedStringArray) -> String:
	var command_parts := PackedStringArray()
	command_parts.append("\"%s\"" % executable)
	for arg: String in args:
		command_parts.append("\"%s\"" % arg.replace("\"", "\\\""))
	return " ".join(command_parts)


func _execute_command_with_json_parse(command: String) -> Dictionary:
	var output: Array = []
	var exit_code := OS.execute("cmd", PackedStringArray(["/C", "%s 2>&1" % command]), output, false)
	var output_lines: Array = []

	if output.size() > 0:
		for line: Variant in output:
			var normalized := str(line).replace("\r\n", "\n")
			var lines := normalized.split("\n")
			for parsed_line: String in lines:
				if not parsed_line.is_empty():
					output_lines.append(parsed_line)
					_append_cli_output_line(parsed_line)

	var json_data := _parse_json_from_output_lines(output_lines)

	return {"exit_code": exit_code, "json_data": json_data}


func _append_cli_output_line(line: String) -> void:
	var parsed_variant := _try_parse_json_line(line)
	if typeof(parsed_variant) != TYPE_DICTIONARY:
		_append_log(line)
		return

	var parsed := parsed_variant as Dictionary
	if _is_progress_json_line(parsed):
		_append_progress_from_json(parsed)
		return

	if _is_final_json_report(parsed):
		# Final report is rendered separately by _display_json_result.
		return

	_append_log(line)


func _try_parse_json_line(line: String) -> Variant:
	var stripped := line.strip_edges()
	if stripped.is_empty() or not stripped.begins_with("{"):
		return null

	var parsed: Variant = JSON.parse_string(stripped)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed

	var sanitized := stripped.replace("[lb]", "[").replace("[rb]", "]")
	var parsed_sanitized: Variant = JSON.parse_string(sanitized)
	if typeof(parsed_sanitized) == TYPE_DICTIONARY:
		return parsed_sanitized

	return null


func _is_progress_json_line(payload: Dictionary) -> bool:
	return str(payload.get("type", "")) == "progress"


func _is_final_json_report(payload: Dictionary) -> bool:
	return payload.has("correct") or payload.has("wrong")


func _append_progress_from_json(payload: Dictionary) -> void:
	var phase := str(payload.get("phase", "progress"))
	var total_models := int(payload.get("totalModels", 0))
	var processed_models := int(payload.get("processedModels", 0))
	var exported_files := int(payload.get("exportedFiles", -1))
	var skipped_files := int(payload.get("skippedFiles", -1))

	var summary := ""
	match phase:
		"start":
			summary = "Progress: starting (%d model(s))" % total_models
		"model-start", "model-processing":
			summary = "Progress: processing model %d/%d" % [processed_models + 1, max(total_models, processed_models + 1)]
		"file-exported":
			summary = "Progress: exported file (%d model(s) processed)" % processed_models
		"model-done", "model-completed":
			summary = "Progress: model completed (%d/%d)" % [processed_models, max(total_models, processed_models)]
		"done":
			summary = "Progress: done (%d/%d model(s))" % [processed_models, max(total_models, processed_models)]
		_:
			summary = "Progress [%s] models %d/%d" % [phase, processed_models, total_models]

	if exported_files >= 0:
		summary += " | exported %d" % exported_files
	if skipped_files >= 0:
		summary += " | skipped %d" % skipped_files

	var source_raw := str(payload.get("source", "")).strip_edges()
	if not source_raw.is_empty():
		summary += " | source %s" % _to_project_res_path(source_raw)

	var output_raw := str(payload.get("output", "")).strip_edges()
	if not output_raw.is_empty():
		summary += " | output %s" % _to_project_res_path(output_raw)

	_append_status(summary, "yellow")


func _parse_json_from_output_lines(output_lines: Array) -> Variant:
	var json_data: Variant = null

	for line_idx: int in range(output_lines.size() - 1, -1, -1):
		var line = str(output_lines[line_idx])
		if line.strip_edges().begins_with("{"):
			var parsed: Variant = JSON.parse_string(line)
			if typeof(parsed) == TYPE_DICTIONARY:
				json_data = parsed
				break

	if json_data == null and not output_lines.is_empty():
		var raw_text := "\n".join(output_lines)
		var raw_start := raw_text.find("{")
		var raw_end := raw_text.rfind("}")
		if raw_start >= 0 and raw_end > raw_start:
			var raw_candidate := raw_text.substr(raw_start, raw_end - raw_start + 1)
			var parsed_raw: Variant = JSON.parse_string(raw_candidate)
			if typeof(parsed_raw) == TYPE_DICTIONARY:
				json_data = parsed_raw
			else:
				var sanitized := raw_candidate.replace("[lb]", "[").replace("[rb]", "]")
				var parsed_sanitized: Variant = JSON.parse_string(sanitized)
				if typeof(parsed_sanitized) == TYPE_DICTIONARY:
					json_data = parsed_sanitized

	return json_data


func _display_json_result(json_data: Dictionary) -> void:
	if json_data.is_empty():
		return

	var correct_list: Array = _safe_array(json_data.get("correct", []))
	var wrong_list: Array = _safe_array(json_data.get("wrong", []))

	if not correct_list.is_empty():
		_append_status("[color=green]Successful exports:[/color]", "green")
		for item_variant: Variant in correct_list:
			var item: Dictionary = _safe_dictionary(item_variant)
			var model_path := str(item.get("model", ""))
			var exported_files: Array = _safe_array(item.get("exported", []))

			var res_model := _to_project_res_path(model_path)
			_append_log("  Model: %s" % res_model)

			for exported_file_variant: Variant in exported_files:
				var exported_file := str(exported_file_variant)
				var res_output := _to_project_res_path(exported_file)
				_append_log("    → %s" % res_output)

	if not wrong_list.is_empty():
		_append_status("Failed exports:", "red")
		for item_variant: Variant in wrong_list:
			var item: Dictionary = _safe_dictionary(item_variant)
			var model_path := str(item.get("model", ""))
			var error_msg := str(item.get("error", "Unknown error"))

			var res_model := _to_project_res_path(model_path)
			_append_status("  Model: %s" % res_model, "red")
			_append_status("    Error: %s" % error_msg, "red")


func _extract_successful_models_from_json(json_data: Dictionary) -> PackedStringArray:
	var result := PackedStringArray()
	var correct_list: Array = _safe_array(json_data.get("correct", []))

	for item_variant: Variant in correct_list:
		var item: Dictionary = _safe_dictionary(item_variant)
		var model_path := str(item.get("model", "")).strip_edges()
		if model_path.is_empty():
			continue
		var normalized := _to_project_res_path(model_path)
		if not result.has(normalized):
			result.append(normalized)

	return result


func _safe_array(value: Variant) -> Array:
	if typeof(value) == TYPE_ARRAY:
		return value as Array
	return []


func _on_organize_by_model_toggled(enabled: bool) -> void:
	if organize_by_model_mode_option == null:
		return
	organize_by_model_mode_option.disabled = not enabled


func _to_project_res_path(path: String) -> String:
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


func _canonicalize_cli_path(path: String) -> String:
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


func _on_bbext_path_text_changed(new_text: String) -> void:
	_save_local_bbext_path(new_text)


func _load_local_bbext_path() -> void:
	var editor_settings := _get_editor_settings()
	if editor_settings == null:
		return

	if editor_settings.has_setting(EDITOR_SETTING_BBEXT_PATH):
		bbext_path_line_edit.text = str(editor_settings.get_setting(EDITOR_SETTING_BBEXT_PATH))


func _save_local_bbext_path(path: String) -> void:
	var editor_settings := _get_editor_settings()
	if editor_settings == null:
		return

	editor_settings.set_setting(EDITOR_SETTING_BBEXT_PATH, path.strip_edges())
	editor_settings.save()


func _get_editor_settings() -> EditorSettings:
	if not Engine.is_editor_hint():
		return null

	return EditorInterface.get_editor_settings()


func _trigger_editor_reimport(target_sources: PackedStringArray = PackedStringArray()) -> void:
	if not Engine.is_editor_hint():
		return

	if not EditorInterface.has_method("get_resource_filesystem"):
		_append_log("Could not trigger editor refresh: resource filesystem API unavailable.")
		return

	var filesystem: EditorFileSystem = EditorInterface.get_resource_filesystem()
	if filesystem == null:
		_append_log("Could not trigger editor refresh: resource filesystem is null.")
		return

	if filesystem.is_scanning():
		_append_log("Editor scan/reimport already in progress. Skipping reimport request.")
		return

	if not target_sources.is_empty() and filesystem.has_method("reimport_files"):
		filesystem.reimport_files(target_sources)
		_append_log("Triggered targeted reimport for %d source file(s)." % target_sources.size())
		return

	filesystem.scan()
	_append_log("Triggered Godot resource scan/reimport.")


func _apply_configured_import_overrides() -> PackedStringArray:
	var effective_overrides := _build_effective_import_overrides()
	if effective_overrides.is_empty():
		return PackedStringArray()

	var input_models := _collect_target_bbmodels_from_ui()
	if input_models.is_empty():
		_append_log("No .bbmodel inputs were found for import override processing.")
		return PackedStringArray()

	var changed_sources := PackedStringArray()
	var applied_count := 0
	
	# Group all overrides by their target import_file to detect duplicates
	var overrides_by_import_file: Dictionary = {}
	
	for bbmodel_path: String in input_models:
		var override_configs := _find_all_overrides_for_bbmodel(bbmodel_path, effective_overrides)
		if override_configs.is_empty():
			continue

		for override_config: Dictionary in override_configs:
			var import_files := _get_override_import_files_from_generated_output(bbmodel_path, override_config)
			if import_files.is_empty():
				_append_log("No import files resolved for override entry: %s" % bbmodel_path)
				continue

			for import_file: String in import_files:
				if not overrides_by_import_file.has(import_file):
					overrides_by_import_file[import_file] = []
				overrides_by_import_file[import_file].append(override_config)

	# Apply overrides, creating file variants when multiple overrides target the same import file
	for import_file: String in overrides_by_import_file.keys():
		var override_list = overrides_by_import_file[import_file]
		
		for idx: int in range(override_list.size()):
			var override_config: Dictionary = override_list[idx]
			var target_file := import_file
			
			# If this is not the first override for this import file, create a variant
			if idx > 0:
				target_file = _create_gltf_variant_for_override(import_file, idx)
				if target_file.is_empty():
					_append_log("Failed to create variant for: %s (variant index %d)" % [import_file, idx])
					continue
			
			var source_for_reimport := _apply_override_to_import_file(target_file, override_config)
			if source_for_reimport.is_empty():
				continue
			applied_count += 1
			if not changed_sources.has(source_for_reimport):
				changed_sources.append(source_for_reimport)

	if applied_count > 0:
		_append_log("Applied %d import override(s)." % applied_count)
	else:
		_append_log("No import override was applied (entries missing or no matching files).")

	return changed_sources


func _build_effective_import_overrides() -> Dictionary:
	var merged_overrides := {}

	for resource_path: String in bbmodel_import_override_resources:
		var parsed_entry := _load_import_override_resource_entry(resource_path)
		if parsed_entry.is_empty():
			continue

		var bbmodel_path := str(parsed_entry.get("bbmodel_path", ""))
		var override_data := _safe_dictionary(parsed_entry.get("override", {}))
		if bbmodel_path.is_empty() or override_data.is_empty():
			continue

		merged_overrides[bbmodel_path] = override_data

	return merged_overrides


func _collect_target_bbmodels_from_ui() -> PackedStringArray:
	var input_value := source_line_edit.text.strip_edges()
	if input_value.is_empty():
		return PackedStringArray()

	if input_type_option.selected == 1:
		var file_path := _to_project_res_path(input_value)
		if file_path.to_lower().ends_with(".bbmodel"):
			return PackedStringArray([file_path])
		return PackedStringArray()

	return _collect_bbmodels_from_directory(input_value)


func _collect_bbmodels_from_directory(directory_path: String) -> PackedStringArray:
	var collected: Array[String] = []
	var absolute_directory := _canonicalize_cli_path(directory_path)
	_collect_bbmodels_from_directory_recursive(absolute_directory, collected)

	var result := PackedStringArray()
	for absolute_file: String in collected:
		var res_file := _to_project_res_path(absolute_file)
		if not result.has(res_file):
			result.append(res_file)

	return result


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


func _find_override_for_bbmodel(bbmodel_path: String, overrides: Dictionary) -> Dictionary:
	var target_key := _normalize_override_key(bbmodel_path)
	var target_file_name := bbmodel_path.get_file().to_lower()
	var target_basename := bbmodel_path.get_file().get_basename().to_lower()

	for key_variant: Variant in overrides.keys():
		var key := str(key_variant)
		var normalized_key := _normalize_override_key(key)
		var key_file_name := key.get_file().to_lower()
		var key_basename := key.get_file().get_basename().to_lower()

		if normalized_key == target_key or key_file_name == target_file_name or key_basename == target_basename:
			return _safe_dictionary(overrides.get(key_variant, {}))

	return {}


func _find_all_overrides_for_bbmodel(bbmodel_path: String, overrides: Dictionary) -> Array:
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
			var override_config := _safe_dictionary(overrides.get(key_variant, {}))
			if not override_config.is_empty():
				result.append(override_config)

	return result


func _normalize_override_key(path_value: String) -> String:
	var as_res_path := _to_project_res_path(path_value)
	return as_res_path.replace("\\", "/").to_lower()


func _get_override_import_files_from_generated_output(bbmodel_path: String, override_config: Dictionary) -> PackedStringArray:
	var result := PackedStringArray()
	var output_base := _resolve_override_output_dir(str(override_config.get("output_dir", "")).strip_edges(), target_line_edit.text.strip_edges())

	if output_base.is_empty():
		return result

	var source_model_file := _find_generated_model_file(bbmodel_path, output_base)
	if source_model_file.is_empty():
		return result

	var import_file := "%s.import" % source_model_file
	if FileAccess.file_exists(import_file):
		result.append(import_file)

	return result


func _apply_override_to_import_file(import_file_path: String, override_config: Dictionary) -> String:
	var import_config := ConfigFile.new()
	var load_error := import_config.load(import_file_path)
	if load_error != OK:
		_append_log("Could not load import file for override: %s" % import_file_path)
		return ""

	var params_override := _safe_dictionary(override_config.get("params", {}))
	for param_key_variant: Variant in params_override.keys():
		var param_key := str(param_key_variant)
		import_config.set_value("params", param_key, params_override.get(param_key_variant))

	var node_overrides := _safe_dictionary(override_config.get("node_overrides", {}))
	if not node_overrides.is_empty():
		var subresources := _safe_dictionary(import_config.get_value("params", "_subresources", {}))
		var nodes := _safe_dictionary(subresources.get("nodes", {}))

		for node_key_variant: Variant in node_overrides.keys():
			var node_key := str(node_key_variant)
			var override_values := _safe_dictionary(node_overrides.get(node_key_variant, {}))
			if override_values.is_empty():
				continue

			if node_key == "*":
				for existing_node_key_variant: Variant in nodes.keys():
					var existing_node_key := str(existing_node_key_variant)
					var existing_values := _safe_dictionary(nodes.get(existing_node_key_variant, {}))
					nodes[existing_node_key] = _merge_dictionaries(existing_values, override_values)
			else:
				var current_node_values := _safe_dictionary(nodes.get(node_key, {}))
				nodes[node_key] = _merge_dictionaries(current_node_values, override_values)

		subresources["nodes"] = nodes
		import_config.set_value("params", "_subresources", subresources)

	var save_error := import_config.save(import_file_path)
	if save_error != OK:
		_append_log("Could not save import override to: %s" % import_file_path)
		return ""

	var source_file := str(import_config.get_value("deps", "source_file", "")).strip_edges()
	if source_file.is_empty():
		source_file = import_file_path.trim_suffix(".import")

	_append_log("Applied import override: %s" % import_file_path)
	return source_file


func _create_gltf_variant_for_override(original_import_file: String, variant_index: int) -> String:
	# original_import_file: res://models/arm/shooting/normal/shooting_arm.gltf.import
	# Get the source GLTF file (remove .import extension)
	var original_gltf := original_import_file.trim_suffix(".import")
	
	# Extract directory, basename, and extension
	var gltf_dir := original_gltf.get_base_dir()
	var gltf_basename := original_gltf.get_file().get_basename()
	var gltf_ext := original_gltf.get_extension()
	
	# Create variant filename
	var variant_gltf_relative := "%s/%s_v%d.%s" % [gltf_dir, gltf_basename, variant_index, gltf_ext]
	var variant_import_relative := "%s.import" % variant_gltf_relative
	
	# Convert to absolute paths for file operations
	var absolute_original_gltf := ProjectSettings.globalize_path(original_gltf)
	var absolute_original_import := ProjectSettings.globalize_path(original_import_file)
	var absolute_variant_gltf := ProjectSettings.globalize_path(variant_gltf_relative)
	var absolute_variant_import := ProjectSettings.globalize_path(variant_import_relative)
	
	# Check if files exist
	if not FileAccess.file_exists(original_gltf):
		_append_log("Source GLTF file not found: %s" % original_gltf)
		return ""
	
	if not FileAccess.file_exists(original_import_file):
		_append_log("Source import file not found: %s" % original_import_file)
		return ""
	
	# Copy GLTF file
	var gltf_error := DirAccess.copy_absolute(absolute_original_gltf, absolute_variant_gltf)
	if gltf_error != OK:
		_append_log("Failed to copy GLTF for variant: %s (error code: %d)" % [absolute_variant_gltf, gltf_error])
		return ""
	
	# Copy .import file  
	var import_error := DirAccess.copy_absolute(absolute_original_import, absolute_variant_import)
	if import_error != OK:
		_append_log("Failed to copy .import for variant: %s (error code: %d)" % [absolute_variant_import, import_error])
		# Clean up the copied GLTF if import copy failed
		DirAccess.remove_absolute(absolute_variant_gltf)
		return ""
	
	_append_log("Created GLTF variant: %s (from %s)" % [variant_gltf_relative, original_gltf])
	return variant_import_relative


func _load_import_override_resource_entry(resource_path: String) -> Dictionary:
	var normalized_resource_path := _to_project_res_path(resource_path.strip_edges())
	if normalized_resource_path.is_empty():
		return {}

	if not FileAccess.file_exists(normalized_resource_path):
		_append_log("Import override resource not found: %s" % normalized_resource_path)
		return {}

	var resource := load(normalized_resource_path)
	if resource == null:
		_append_log("Could not load import override resource: %s" % normalized_resource_path)
		return {}

	if not bool(resource.get("enabled")):
		return {}

	var bbmodel_path := _to_project_res_path(str(resource.get("bbmodel_path")).strip_edges())
	if bbmodel_path.is_empty():
		_append_log("Import override resource has no bbmodel_path: %s" % normalized_resource_path)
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
			for node_path_raw: String in _safe_string_array(resource.get("node_paths")):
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


func _normalize_node_override_key(raw_value: String) -> String:
	var value := raw_value.strip_edges()
	if value.is_empty():
		return ""
	if value == "*":
		return "*"
	if value.begins_with("PATH:"):
		return value
	return "PATH:%s" % value


func _safe_dictionary(value: Variant) -> Dictionary:
	if typeof(value) == TYPE_DICTIONARY:
		return (value as Dictionary).duplicate(true)
	return {}


func _safe_string_array(value: Variant) -> PackedStringArray:
	var result := PackedStringArray()
	if typeof(value) == TYPE_PACKED_STRING_ARRAY:
		for item: String in value:
			result.append(str(item))
		return result

	if typeof(value) == TYPE_ARRAY:
		for item: Variant in value:
			result.append(str(item))

	return result


func _resolve_override_output_dir(raw_output_dir: String, base_output_dir: String) -> String:
	var normalized_base := _to_project_res_path(base_output_dir.strip_edges())
	var raw := raw_output_dir.strip_edges()
	if raw.is_empty():
		return normalized_base

	if raw.begins_with("res://") or raw.begins_with("user://"):
		return _to_project_res_path(raw)

	var normalized_raw := raw.replace("\\", "/")
	var is_windows_absolute := normalized_raw.length() >= 3 and normalized_raw[1] == ":" and normalized_raw[2] == "/"
	var is_unix_absolute := normalized_raw.begins_with("/")
	if is_windows_absolute or is_unix_absolute:
		return _to_project_res_path(raw)

	if normalized_base.is_empty():
		return _to_project_res_path(raw)

	return normalized_base.path_join(normalized_raw).simplify_path()


func _find_override_resources_recursive(root_path: String) -> PackedStringArray:
	var result := PackedStringArray()
	var normalized_root := _to_project_res_path(root_path.strip_edges())
	if normalized_root.is_empty():
		return result

	_collect_override_resources_recursive(normalized_root, result)
	return result


func _collect_override_resources_recursive(directory_path: String, result: PackedStringArray) -> void:
	var dir := DirAccess.open(directory_path)
	if dir == null:
		_append_log("Could not open override resource search path: %s" % directory_path)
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
			_collect_override_resources_recursive(entry_path, result)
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


func _merge_dictionaries(base_dict: Dictionary, patch_dict: Dictionary) -> Dictionary:
	var merged := base_dict.duplicate(true)
	for key_variant: Variant in patch_dict.keys():
		merged[key_variant] = patch_dict.get(key_variant)
	return merged
