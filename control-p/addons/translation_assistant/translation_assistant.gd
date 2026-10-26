@tool
extends EditorPlugin


func _enable_plugin() -> void:
	pass


func _disable_plugin() -> void:
	pass


func _enter_tree() -> void:
	add_tool_menu_item("Export MsgIDs from Maps", _on_export_msgids_from_maps_pressed)	


func _exit_tree() -> void:
	remove_tool_menu_item("Export MsgIDs from Maps")


func _on_export_msgids_from_maps_pressed() -> void:
	var dir: DirAccess = DirAccess.open("res://maps")
	var files: PackedStringArray = dir.get_files()

	var pot_file: FileAccess = FileAccess.open("res://i18n.pot", FileAccess.READ_WRITE)
	pot_file.seek_end()

	var all_values: Array[String] = []
	for file in files:
		if not file.ends_with(".map"):
			continue

		var map_path: String = "res://maps/" + file
		var map_file: FileAccess = FileAccess.open(map_path, FileAccess.READ)
		if not map_file:
			continue

		var values: Array[String] = []

		while not map_file.eof_reached():
			var line: String = map_file.get_line()
			var emitter_value: String = _process_emitters_line(line)
			if line.contains("emitters") and not emitter_value.is_empty():
				var emitter_values: PackedStringArray = emitter_value.split(" ", false)
				print("Found emitter value: ", emitter_values)
				values.append_array(emitter_values)

		map_file.close()

		for value in values:
			if value in all_values or value.is_empty():
				continue

			all_values.append(value)
			pot_file.store_line('')
			pot_file.store_line('msgid "%s"' % value)
			pot_file.store_line('msgstr ""')
			pot_file.store_line('')

	pot_file.close()


func _process_emitters_line(line: String) -> String:
	var regex: RegEx = RegEx.new()
	regex.compile('"emitters"\\s+"([^"]+)"')
	
	var result: RegExMatch = regex.search(line)
	
	if result:
		return result.get_string(1)
	
	return ""
