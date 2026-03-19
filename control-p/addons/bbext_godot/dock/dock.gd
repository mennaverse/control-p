@tool
extends Control


const DEFAULT_CONFIG_PATH := "res://bbext_godot_config.json"
const EDITOR_SETTING_BBEXT_PATH := "bbext_godot/bbext_path"

enum DialogPurpose {
	NONE,
	SELECT_BBEXT_PATH,
	SELECT_INPUT,
	SELECT_OUTPUT,
	SELECT_CONFIG_LOAD,
	SELECT_CONFIG_SAVE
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

var input_type_option: OptionButton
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

var config_path_line_edit: LineEdit
var save_config_button: Button
var load_config_button: Button
var copy_command_button: Button


func _ready() -> void:
	if not Engine.is_editor_hint():
		return

	_build_dynamic_ui()
	_setup_log_output()
	_setup_file_dialog()
	_connect_signals()

	if FileAccess.file_exists(DEFAULT_CONFIG_PATH):
		_load_config(DEFAULT_CONFIG_PATH)
	else:
		_append_log("No configuration file found. Using defaults.")

	_load_local_bbext_path()


func _build_dynamic_ui() -> void:
	clear_log_button.pressed.connect(log_rich_label.clear)

	input_type_option = OptionButton.new()
	input_type_option.add_item("Folder (recommended)")
	input_type_option.add_item("File .bbmodel")
	input_type_option.selected = 0
	_add_labeled_row("Input Type", input_type_option)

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


func _setup_log_output() -> void:
	log_rich_label.bbcode_enabled = true
	log_rich_label.clear()


func _setup_file_dialog() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	add_child(file_dialog)


func _connect_signals() -> void:
	bbext_path_find_button.pressed.connect(_on_bbext_find_pressed)
	bbext_path_line_edit.text_changed.connect(_on_bbext_path_text_changed)
	organize_by_model_toggle.toggled.connect(_on_organize_by_model_toggled)
	source_find_button.pressed.connect(_on_source_find_pressed)
	target_find_button.pressed.connect(_on_target_find_pressed)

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


func _on_target_find_pressed() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_OUTPUT
	file_dialog.title = "Select output folder"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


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

	var executable := _canonicalize_cli_path(_resolve_bbext_executable(bbext_path_line_edit.text.strip_edges()))
	var args := _build_bbext_args()
	var command := _build_shell_command(executable, args)

	generate_button.disabled = true
	_append_status("Starting BBExt generate...", "yellow")
	_append_log("$ %s" % command)

	var output: Array = []
	var exit_code := OS.execute("cmd", PackedStringArray(["/C", "%s 2>&1" % command]), output, false)

	if output.size() > 0:
		for line: Variant in output:
			var normalized := str(line).replace("\r\n", "\n")
			var lines := normalized.split("\n")
			for parsed_line: String in lines:
				if not parsed_line.is_empty():
					_append_log(parsed_line)

	if exit_code == 0:
		_append_status("BBExt generate finished successfully.", "green")
		_trigger_editor_reimport()
	else:
		_append_status("BBExt generate failed. Review the error log above.", "red")
		_append_log("Exit code: %d" % exit_code)

	generate_button.disabled = false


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
		DialogPurpose.SELECT_CONFIG_LOAD, DialogPurpose.SELECT_CONFIG_SAVE:
			config_path_line_edit.text = path

	current_dialog_purpose = DialogPurpose.NONE


func _on_file_dialog_dir_selected(path: String) -> void:
	match current_dialog_purpose:
		DialogPurpose.SELECT_INPUT:
			source_line_edit.text = _to_project_res_path(path)
		DialogPurpose.SELECT_OUTPUT:
			target_line_edit.text = _to_project_res_path(path)

	current_dialog_purpose = DialogPurpose.NONE


func _validate_required_paths() -> String:
	if source_line_edit.text.strip_edges().is_empty():
		return "Set --input before running."
	if target_line_edit.text.strip_edges().is_empty():
		return "Set --output before running."
	return ""


func _build_bbext_args() -> PackedStringArray:
	var args := PackedStringArray()
	args.append_array(["--input", _canonicalize_cli_path(source_line_edit.text.strip_edges())])
	args.append_array(["--output", _canonicalize_cli_path(target_line_edit.text.strip_edges())])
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

	return args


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
		"input_type": input_type_option.selected,
		"input": source_line_edit.text,
		"output": target_line_edit.text,
		"extension": _get_selected_extension(),
		"scale": scale_spin.value,
		"model_scale": model_scale_spin.value,
		"split_by_texture": split_by_texture_toggle.button_pressed,
		"split_by_all_declared_textures": split_by_all_declared_textures_toggle.button_pressed,
		"organize_by_model": organize_by_model_toggle.button_pressed,
		"organize_by_model_mode": _get_organize_by_model_mode(),
		"embed_textures": embed_textures_toggle.button_pressed,
		"export_groups_as_armature": export_groups_as_armature_toggle.button_pressed,
		"export_animations": export_animations_toggle.button_pressed,
		"overwrite": overwrite_toggle.button_pressed
	}

	var file := FileAccess.open(config_path, FileAccess.WRITE)
	if file == null:
		_append_log("Could not save configuration to: %s" % config_path)
		return

	file.store_string(JSON.stringify(config, "\t"))
	file.close()
	_append_log("Configuration saved to: %s" % config_path)


func _load_config(config_path: String) -> void:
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

	var config: Dictionary = parsed

	input_type_option.selected = int(config.get("input_type", input_type_option.selected))
	source_line_edit.text = str(config.get("input", source_line_edit.text))
	target_line_edit.text = str(config.get("output", target_line_edit.text))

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

	config_path_line_edit.text = config_path
	_append_log("Configuration loaded from: %s" % config_path)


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


func _build_shell_command(executable: String, args: PackedStringArray) -> String:
	var command_parts := PackedStringArray()
	command_parts.append("\"%s\"" % executable)
	for arg: String in args:
		command_parts.append("\"%s\"" % arg.replace("\"", "\\\""))
	return " ".join(command_parts)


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


func _trigger_editor_reimport() -> void:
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
		_append_log("Editor scan/reimport already in progress. Skipping duplicate reimport request.")
		return

	filesystem.scan()
	_append_log("Triggered Godot resource scan/reimport.")
