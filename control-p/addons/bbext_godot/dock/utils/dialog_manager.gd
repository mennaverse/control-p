## Manager for BBExt dialogs
class_name BBExtDialogManager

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

var file_dialog: FileDialog
var current_dialog_purpose: DialogPurpose = DialogPurpose.NONE
var ui_builder: BBExtUIBuilder


func _init(p_ui_builder: BBExtUIBuilder) -> void:
	ui_builder = p_ui_builder
	_setup_file_dialog()


## Configures the FileDialog
func _setup_file_dialog() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	ui_builder.root_vbox.add_child(file_dialog)


## Opens dialog to select bbext executable
func open_bbext_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_BBEXT_PATH
	file_dialog.title = "Select bbext executable"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.exe ; Executable", "*.cmd ; CMD Script", "*.bat ; BAT Script", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select input
func open_source_dialog(input_type_option: OptionButton) -> void:
	current_dialog_purpose = DialogPurpose.SELECT_INPUT
	file_dialog.title = "Select input (file or folder)"
	if input_type_option.selected == 1:
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	else:
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray(["*.bbmodel ; Blockbench Model", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select manifest
func open_manifest_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST
	file_dialog.title = "Select manifest JSON"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.json ; JSON", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select output
func open_target_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_OUTPUT
	file_dialog.title = "Select output folder"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select manifest/spec input
func open_manifest_spec_input_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_INPUT
	file_dialog.title = "Select input folder for manifest generation"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select manifest/spec output
func open_manifest_spec_output_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_OUTPUT
	file_dialog.title = "Select output folder (optional)"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	file_dialog.filters = PackedStringArray()
	file_dialog.popup_centered_ratio(0.7)


## Opens dialog to select manifest/spec path
func open_manifest_spec_path_dialog() -> void:
	current_dialog_purpose = DialogPurpose.SELECT_MANIFEST_SPEC_PATH
	file_dialog.title = "Select manifest/spec JSON"
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.filters = PackedStringArray(["*.json ; JSON", "* ; All files"])
	file_dialog.popup_centered_ratio(0.7)


## Returns current dialog purpose
func get_current_dialog_purpose() -> DialogPurpose:
	return current_dialog_purpose


## Clears purpose after use
func clear_dialog_purpose() -> void:
	current_dialog_purpose = DialogPurpose.NONE
