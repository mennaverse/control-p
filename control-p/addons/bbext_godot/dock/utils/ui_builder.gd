## Manager for building dynamic UI elements
class_name BBExtUIBuilder

var root_vbox: VBoxContainer
var generate_button: Button
var log_rich_label: RichTextLabel


func _init(p_root_vbox: VBoxContainer, p_generate_button: Button, p_log_rich_label: RichTextLabel) -> void:
	root_vbox = p_root_vbox
	generate_button = p_generate_button
	log_rich_label = p_log_rich_label


## Builds all dynamic UI elements
func build_dynamic_ui() -> Dictionary:
	var ui_components := {}

	# Run Mode
	ui_components["run_mode_option"] = OptionButton.new()
	ui_components["run_mode_option"].add_item("Input/Folder mode")
	ui_components["run_mode_option"].add_item("Manifest mode")
	ui_components["run_mode_option"].selected = 0
	add_labeled_row("Run Mode", ui_components["run_mode_option"])

	# Input Type
	ui_components["input_type_option"] = OptionButton.new()
	ui_components["input_type_option"].add_item("Folder (recommended)")
	ui_components["input_type_option"].add_item("File .bbmodel")
	ui_components["input_type_option"].selected = 0
	add_labeled_row("Input Type", ui_components["input_type_option"])

	# Manifest Path
	var manifest_row := create_line_edit_button_row("Manifest", "Manifest .json", "Find")
	ui_components["manifest_path_line_edit"] = manifest_row["line_edit"]
	ui_components["manifest_path_line_edit"].text = "res://bbext.manifest.json"
	ui_components["manifest_find_button"] = manifest_row["button"]
	manifest_row["container"].visible = false

	# Manifest/Spec Path
	var manifest_spec_row := create_line_edit_button_row("Manifest/Spec Path", "Manifest/Spec .json", "Find")
	ui_components["manifest_spec_path_main_line_edit"] = manifest_spec_row["line_edit"]
	ui_components["manifest_spec_path_main_line_edit"].text = "res://bbext.manifest.json"
	ui_components["manifest_spec_path_main_find_button"] = manifest_spec_row["button"]

	# Extension
	ui_components["extension_option"] = OptionButton.new()
	ui_components["extension_option"].add_item("obj")
	ui_components["extension_option"].add_item("gltf")
	ui_components["extension_option"].add_item("gltf-three")
	ui_components["extension_option"].add_item("fbx")
	ui_components["extension_option"].selected = 1
	add_labeled_row("Extension", ui_components["extension_option"])

	# Scale
	ui_components["scale_spin"] = create_scale_spinbox(0.0625)
	add_labeled_row("Scale (--scale)", ui_components["scale_spin"])

	# Model Scale
	ui_components["model_scale_spin"] = create_scale_spinbox(0.0625)
	add_labeled_row("Model Scale (--model-scale)", ui_components["model_scale_spin"])

	# Split by texture
	ui_components["split_by_texture_toggle"] = add_toggle("--split-by-texture")

	# Split by all declared textures
	ui_components["split_by_all_declared_textures_toggle"] = add_toggle("--split-by-all-declared-textures")

	# Organize by model
	ui_components["organize_by_model_toggle"] = add_toggle("--organize-by-model")
	ui_components["organize_by_model_mode_option"] = OptionButton.new()
	ui_components["organize_by_model_mode_option"].add_item("file-name")
	ui_components["organize_by_model_mode_option"].add_item("model-id")
	ui_components["organize_by_model_mode_option"].selected = 0
	ui_components["organize_by_model_mode_option"].disabled = true
	add_labeled_row("Organize by model mode", ui_components["organize_by_model_mode_option"])

	# Other toggles
	ui_components["embed_textures_toggle"] = add_toggle("--embed-textures")
	ui_components["export_groups_as_armature_toggle"] = add_toggle("--export-groups-as-armature")
	ui_components["export_animations_toggle"] = add_toggle("--export-animations")
	ui_components["overwrite_toggle"] = add_toggle("--overwrite")
	ui_components["clean_output_toggle"] = add_toggle("--clean-output")
	ui_components["clean_output_godot_toggle"] = add_toggle("--clean-output-godot")

	# Config File
	var config_hbox := HBoxContainer.new()
	config_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var config_label := Label.new()
	config_label.text = "Config File"
	config_hbox.add_child(config_label)

	ui_components["config_path_line_edit"] = LineEdit.new()
	ui_components["config_path_line_edit"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_components["config_path_line_edit"].placeholder_text = "res://bbext_godot_config.tres"
	ui_components["config_path_line_edit"].text = "res://bbext_godot_config.tres"
	config_hbox.add_child(ui_components["config_path_line_edit"])

	ui_components["save_config_button"] = Button.new()
	ui_components["save_config_button"].text = "Save"
	config_hbox.add_child(ui_components["save_config_button"])

	ui_components["load_config_button"] = Button.new()
	ui_components["load_config_button"].text = "Load"
	config_hbox.add_child(ui_components["load_config_button"])

	root_vbox.add_child(config_hbox)
	root_vbox.move_child(config_hbox, root_vbox.get_child_count() - 1)

	ui_components["copy_command_button"] = Button.new()
	ui_components["copy_command_button"].text = "Copy Command"
	ui_components["copy_command_button"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(ui_components["copy_command_button"])

	root_vbox.move_child(generate_button, root_vbox.get_child_count() - 1)

	return ui_components


## Adiciona uma linha com label e controle
func add_labeled_row(label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.text = label_text
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)

	root_vbox.add_child(row)
	root_vbox.move_child(row, max(generate_button.get_index(), 0))


## Creates a row with LineEdit and Button
func create_line_edit_button_row(label_text: String, placeholder_text: String, button_text: String) -> Dictionary:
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


## Creates a row in a container with LineEdit and Button
func create_dialog_line_edit_button_row(container: Control, label_text: String, placeholder_text: String, button_text: String) -> Dictionary:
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


## Adds a row with label and control in a container
func add_dialog_labeled_row(container: Control, label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var label := Label.new()
	label.custom_minimum_size = Vector2(180, 0)
	label.text = label_text
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)

	container.add_child(row)


## Adds a Toggle (CheckBox)
func add_toggle(label_text: String) -> CheckBox:
	var checkbox := CheckBox.new()
	checkbox.text = label_text
	root_vbox.add_child(checkbox)
	root_vbox.move_child(checkbox, max(generate_button.get_index(), 0))
	return checkbox


## Creates a SpinBox for scale
func create_scale_spinbox(default_value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = 0.0001
	spin.max_value = 1000.0
	spin.step = 0.0001
	spin.value = default_value
	spin.allow_greater = true
	spin.allow_lesser = false
	return spin
