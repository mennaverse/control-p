## JSON and BBExt output parser
class_name BBExtOutputParser


## Attempts to parse a line as JSON
static func try_parse_json_line(line: String) -> Variant:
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


## Checks if line is a JSON progress message
static func is_progress_json_line(payload: Dictionary) -> bool:
	return str(payload.get("type", "")) == "progress"


## Checks if it's a final JSON report
static func is_final_json_report(payload: Dictionary) -> bool:
	return payload.has("correct") or payload.has("wrong")


## Parses JSON from output lines
static func parse_json_from_output_lines(output_lines: Array) -> Variant:
	# First, try to recover the final summary JSON from a multi-line tail block.
	# BBExt may output summary with [lb]/[rb] escaping and line breaks.
	var normalized_lines: Array[String] = []
	for line_variant: Variant in output_lines:
		var line := str(line_variant)
		normalized_lines.append(line.replace("[lb]", "[").replace("[rb]", "]"))

	var normalized_text := "\n".join(normalized_lines)
	var correct_token_idx := normalized_text.rfind("\"correct\"")
	if correct_token_idx >= 0:
		var start_idx := normalized_text.rfind("{", correct_token_idx)
		if start_idx >= 0:
			var end_idx := normalized_text.rfind("}")
			while end_idx > start_idx:
				var candidate := normalized_text.substr(start_idx, end_idx - start_idx + 1).strip_edges()
				var parsed_candidate: Variant = JSON.parse_string(candidate)
				if typeof(parsed_candidate) == TYPE_DICTIONARY and is_final_json_report(parsed_candidate as Dictionary):
					return parsed_candidate
				end_idx = normalized_text.rfind("}", end_idx - 1)

	for start_idx: int in range(normalized_lines.size() - 1, -1, -1):
		var first_line_raw := normalized_lines[start_idx].strip_edges()
		var brace_idx := first_line_raw.find("{")
		if brace_idx < 0:
			continue

		var first_line := first_line_raw.substr(brace_idx)
		var tail_lines: Array[String] = [first_line]
		for line_idx: int in range(start_idx + 1, normalized_lines.size()):
			tail_lines.append(normalized_lines[line_idx])

		var candidate_block := "\n".join(tail_lines).strip_edges()
		if candidate_block.is_empty():
			continue

		var parsed_block: Variant = JSON.parse_string(candidate_block)
		if typeof(parsed_block) == TYPE_DICTIONARY and is_final_json_report(parsed_block as Dictionary):
			return parsed_block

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


## Extracts successful models from JSON
static func extract_successful_models_from_json(json_data: Dictionary) -> PackedStringArray:
	var result := PackedStringArray()
	var correct_list: Array = safe_array(json_data.get("correct", []))

	for item_variant: Variant in correct_list:
		var item: Dictionary = safe_dictionary(item_variant)
		var model_path := str(item.get("model", "")).strip_edges()
		if model_path.is_empty():
			continue
		var normalized := BBExtPathUtils.to_project_res_path(model_path)
		if not result.has(normalized):
			result.append(normalized)

	return result


## Utility to convert Variant to Array
static func safe_array(value: Variant) -> Array:
	if typeof(value) == TYPE_ARRAY:
		return value as Array
	return []


## Utility to convert Variant to Dictionary
static func safe_dictionary(value: Variant) -> Dictionary:
	if typeof(value) == TYPE_DICTIONARY:
		return (value as Dictionary).duplicate(true)
	return {}


## Utility to convert Variant to PackedStringArray
static func safe_string_array(value: Variant) -> PackedStringArray:
	var result := PackedStringArray()
	if typeof(value) == TYPE_PACKED_STRING_ARRAY:
		for item: String in value:
			result.append(str(item))
		return result

	if typeof(value) == TYPE_ARRAY:
		for item: Variant in value:
			result.append(str(item))

	return result
