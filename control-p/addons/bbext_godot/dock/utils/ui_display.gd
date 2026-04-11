## Manager for display of output and logging
class_name BBExtUIDisplay

var log_rich_label: RichTextLabel


func _init(p_log_rich_label: RichTextLabel) -> void:
	log_rich_label = p_log_rich_label
	log_rich_label.bbcode_enabled = true
	log_rich_label.clear()


## Adds line to log
func append_log(message: String) -> void:
	if log_rich_label == null:
		return
	log_rich_label.append_text("%s\n" % _escape_bbcode(message))
	log_rich_label.scroll_to_line(log_rich_label.get_line_count())


## Adds colored status to log
func append_status(message: String, color_name: String) -> void:
	if log_rich_label == null:
		return
	log_rich_label.append_text("[color=%s]%s[/color]\n" % [color_name, _escape_bbcode(message)])
	log_rich_label.scroll_to_line(log_rich_label.get_line_count())


## Processes and displays CLI output line
func append_cli_output_line(line: String) -> void:
	var stripped := line.strip_edges()
	if stripped.contains("\"correct\"") and (stripped.begins_with("{") or stripped.contains("{")):
		# Final summary may arrive split across multiple lines; formatted output is rendered later.
		return

	var parsed_variant := BBExtOutputParser.try_parse_json_line(line)
	if typeof(parsed_variant) != TYPE_DICTIONARY:
		append_log(line)
		return

	var parsed := parsed_variant as Dictionary
	if BBExtOutputParser.is_progress_json_line(parsed):
		_append_progress_from_json(parsed)
		return

	if BBExtOutputParser.is_final_json_report(parsed):
		return

	append_log(line)


## Displays BBExt JSON result
func display_json_result(json_data: Dictionary) -> void:
	if json_data.is_empty():
		return

	var correct_list: Array = BBExtOutputParser.safe_array(json_data.get("correct", []))
	var wrong_list: Array = BBExtOutputParser.safe_array(json_data.get("wrong", []))

	if not correct_list.is_empty():
		append_status("Successful exports:", "green")
		for item_variant: Variant in correct_list:
			var item: Dictionary = BBExtOutputParser.safe_dictionary(item_variant)
			var model_path := str(item.get("model", ""))
			var exported_files: Array = BBExtOutputParser.safe_array(item.get("exported", []))

			var res_model := BBExtPathUtils.to_project_res_path(model_path)
			append_log("  Model: %s" % res_model)

			for exported_file_variant: Variant in exported_files:
				var exported_file := str(exported_file_variant)
				var res_output := BBExtPathUtils.to_project_res_path(exported_file)
				append_log("    → %s" % res_output)

	if not wrong_list.is_empty():
		append_status("Failed exports:", "red")
		for item_variant: Variant in wrong_list:
			var item: Dictionary = BBExtOutputParser.safe_dictionary(item_variant)
			var model_path := str(item.get("model", ""))
			var error_msg := str(item.get("error", "Unknown error"))

			var res_model := BBExtPathUtils.to_project_res_path(model_path)
			append_status("  Model: %s" % res_model, "red")
			append_status("    Error: %s" % error_msg, "red")


## Adds JSON progress to log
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
		summary += " | source %s" % BBExtPathUtils.to_project_res_path(source_raw)

	var output_raw := str(payload.get("output", "")).strip_edges()
	if not output_raw.is_empty():
		summary += " | output %s" % BBExtPathUtils.to_project_res_path(output_raw)

	append_status(summary, "yellow")


## Escapes BBCode characters
func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]").replace("]", "[rb]")
