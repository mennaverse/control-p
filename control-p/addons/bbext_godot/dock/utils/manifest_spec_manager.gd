## Manager for manifest/spec dialog
class_name BBExtManifestSpecManager

var manifest_spec_dialog: AcceptDialog
var manifest_spec_input_line_edit: LineEdit
var manifest_spec_path_line_edit: LineEdit
var manifest_spec_name_by_option: OptionButton
var pending_manifest_spec_path := ""


func _init() -> void:
	pass


## Configures the manifest/spec dialog
func setup_manifest_spec_dialog(ui_builder: BBExtUIBuilder, append_log_callback: Callable) -> void:
	if manifest_spec_dialog != null:
		return

	manifest_spec_dialog = AcceptDialog.new()
	manifest_spec_dialog.ok_button_text = "Generate"
	manifest_spec_dialog.add_cancel_button("Cancel")
	manifest_spec_dialog.min_size = Vector2i(760, 320)
	ui_builder.root_vbox.add_child(manifest_spec_dialog)
	manifest_spec_dialog.canceled.connect(func(): _on_manifest_spec_dialog_cancel_pressed())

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

	var input_row := ui_builder.create_dialog_line_edit_button_row(content, "Input Folder", "res://models", "Find")
	manifest_spec_input_line_edit = input_row["line_edit"]

	var manifest_row := ui_builder.create_dialog_line_edit_button_row(content, "Manifest Path", "res://bbext.manifest.json", "Find")
	manifest_spec_path_line_edit = manifest_row["line_edit"]
	manifest_spec_path_line_edit.text = "res://bbext.manifest.json"

	manifest_spec_name_by_option = OptionButton.new()
	manifest_spec_name_by_option.add_item("file-name")
	manifest_spec_name_by_option.add_item("model-id")
	manifest_spec_name_by_option.selected = 0
	ui_builder.add_dialog_labeled_row(content, "Manifest Name By", manifest_spec_name_by_option)

	manifest_spec_dialog.confirmed.connect(func(): _on_manifest_spec_dialog_confirmed(append_log_callback))


## Opens the modal
func open_manifest_spec_modal(manifest_spec_path_main_line_edit: LineEdit) -> void:
	_ensure_manifest_spec_dialog_initialized()
	if manifest_spec_dialog == null:
		return
	if manifest_spec_path_line_edit == null:
		return
	if manifest_spec_path_main_line_edit != null and not manifest_spec_path_main_line_edit.text.strip_edges().is_empty():
		manifest_spec_path_line_edit.text = manifest_spec_path_main_line_edit.text
	if manifest_spec_path_line_edit.text.strip_edges().is_empty():
		manifest_spec_path_line_edit.text = "res://bbext.manifest.json"
		if manifest_spec_path_main_line_edit != null:
			manifest_spec_path_main_line_edit.text = "res://bbext.manifest.json"
	manifest_spec_dialog.popup_centered_ratio(0.5)


## Processes dialog confirmation
func _on_manifest_spec_dialog_confirmed(append_log_callback: Callable) -> void:
	if manifest_spec_input_line_edit == null or manifest_spec_path_line_edit == null or manifest_spec_name_by_option == null:
		append_log_callback.call("Manifest/spec dialog fields are not initialized.")
		return

	var input_folder := manifest_spec_input_line_edit.text.strip_edges()
	if input_folder.is_empty():
		append_log_callback.call("Set --input folder in the manifest/spec modal.")
		return

	var manifest_path := manifest_spec_path_line_edit.text.strip_edges()
	if manifest_path.is_empty():
		manifest_path = "res://bbext.manifest.json"

	pending_manifest_spec_path = manifest_path
	if manifest_spec_dialog != null:
		manifest_spec_dialog.get_ok_button().disabled = true


## Processes dialog cancellation
func _on_manifest_spec_dialog_cancel_pressed() -> void:
	if manifest_spec_dialog != null:
		manifest_spec_dialog.hide()


## Initializes dialog if necessary
func _ensure_manifest_spec_dialog_initialized() -> void:
	if manifest_spec_dialog != null and manifest_spec_path_line_edit != null:
		return


## Gets dialog values
func get_manifest_spec_values() -> Dictionary:
	return {
		"input_folder": manifest_spec_input_line_edit.text.strip_edges() if manifest_spec_input_line_edit else "",
		"manifest_path": manifest_spec_path_line_edit.text.strip_edges() if manifest_spec_path_line_edit else "res://bbext.manifest.json",
		"name_by": _get_manifest_spec_name_by()
	}


## Returns selected name by
func _get_manifest_spec_name_by() -> String:
	if manifest_spec_name_by_option == null or manifest_spec_name_by_option.selected < 0:
		return "file-name"
	return manifest_spec_name_by_option.get_item_text(manifest_spec_name_by_option.selected)


## Finds the pending spec path
func get_pending_spec_path() -> String:
	return pending_manifest_spec_path


## Clears the pending spec path
func clear_pending_spec_path() -> void:
	pending_manifest_spec_path = ""


## Enables/disables OK button
func set_ok_button_enabled(enabled: bool) -> void:
	if manifest_spec_dialog != null:
		manifest_spec_dialog.get_ok_button().disabled = not enabled
