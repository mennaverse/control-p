## Executor for BBExt commands (threads and streaming)
class_name BBExtCommandExecutor

var command_thread: Thread
var command_thread_running := false
var command_thread_kind := ""
var stream_process_running := false
var stream_process_pid := -1
var stream_process_kind := ""
var stream_exit_code := -1
var stream_output_lines: Array = []
var stream_pipe_thread: Thread


## Initializes state variables
func _init() -> void:
	pass


## Cleans up on exit
func cleanup() -> void:
	_stop_streaming_process_state()
	if command_thread_running and command_thread != null:
		_wait_thread_if_started(command_thread)
	command_thread_running = false
	command_thread = null
	command_thread_kind = ""


## Starts thread to execute command
func start_command_thread(command: String, kind: String, append_log_callback: Callable) -> bool:
	if stream_process_running:
		append_log_callback.call("A BBExt command is already running. Wait for it to finish.")
		return false

	if command_thread_running:
		append_log_callback.call("A BBExt command is already running. Wait for it to finish.")
		return false

	command_thread = Thread.new()
	command_thread_kind = kind
	var start_error := command_thread.start(_thread_execute_command.bind(command))
	if start_error != OK:
		command_thread = null
		command_thread_kind = ""
		append_log_callback.call("Could not start BBExt command thread (error code: %d)." % start_error)
		return false

	command_thread_running = true
	return true


## Starts a streaming process with pipe
func start_streaming_process(command: String, kind: String, append_log_callback: Callable) -> bool:
	if stream_process_running or command_thread_running:
		append_log_callback.call("A BBExt command is already running. Wait for it to finish.")
		return false

	stream_output_lines.clear()
	stream_exit_code = -1
	stream_process_kind = kind
	stream_process_running = true
	stream_pipe_thread = Thread.new()

	var wrapped_command := "%s 2>&1 & echo __BBEXT_EXIT__%%errorlevel%%" % command
	var start_error := stream_pipe_thread.start(_thread_stream_command_with_pipe.bind(wrapped_command, append_log_callback))
	if start_error != OK:
		append_log_callback.call("Could not start streaming BBExt process.")
		_stop_streaming_process_state()
		return false

	return true


## Returns if a command thread is running
func is_command_thread_running() -> bool:
	return command_thread_running or stream_process_running


## Waits for completion and returns result
func wait_command_thread_result() -> Dictionary:
	if command_thread_running and command_thread != null:
		if command_thread.is_alive():
			return {}

		var result_variant: Variant = command_thread.wait_to_finish()
		var finished_kind := command_thread_kind
		command_thread_running = false
		command_thread = null

		var result := BBExtOutputParser.safe_dictionary(result_variant)
		result["kind"] = finished_kind
		command_thread_kind = ""
		return result

	if stream_process_running:
		if stream_pipe_thread != null and stream_pipe_thread.is_alive():
			return {}

		if stream_pipe_thread != null:
			_wait_thread_if_started(stream_pipe_thread)

		var output_copy := stream_output_lines.duplicate(true)
		var finished_stream_kind := stream_process_kind
		var result := {
			"was_streaming": true,
			"kind": finished_stream_kind,
			"exit_code": stream_exit_code,
			"output_lines": output_copy,
			"json_data": BBExtOutputParser.parse_json_from_output_lines(output_copy)
		}

		_stop_streaming_process_state()
		return result

	return {}


## Returns the execution type
func get_command_thread_kind() -> String:
	if not command_thread_kind.is_empty():
		return command_thread_kind
	if stream_process_running:
		return stream_process_kind
	return command_thread_kind


## Executes command directly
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

	var json_data := BBExtOutputParser.parse_json_from_output_lines(output_lines)
	return {
		"exit_code": exit_code,
		"output_lines": output_lines,
		"json_data": json_data
	}


## Executes command with streaming via pipe
func _thread_stream_command_with_pipe(command_with_exit_marker: String, append_log_callback: Callable) -> void:
	if not OS.has_method("execute_with_pipe"):
		var fallback := _thread_execute_command(command_with_exit_marker)
		var fallback_exit_code := int(fallback.get("exit_code", -1))
		for line_variant: Variant in BBExtOutputParser.safe_array(fallback.get("output_lines", [])):
			var line := str(line_variant)
			if line.begins_with("__BBEXT_EXIT__"):
				stream_exit_code = int(line.trim_prefix("__BBEXT_EXIT__").strip_edges())
				continue
			stream_output_lines.append(line.replace("\r", "").strip_edges())

		if stream_exit_code < 0:
			stream_exit_code = fallback_exit_code
		# Signals completion
		return

	var process_variant: Variant = OS.call("execute_with_pipe", "cmd", PackedStringArray(["/C", command_with_exit_marker]), false)
	if typeof(process_variant) != TYPE_DICTIONARY:
		return

	var process_dict := process_variant as Dictionary
	stream_process_pid = int(process_dict.get("pid", -1))
	var stdio: Variant = process_dict.get("stdio", null)
	if stdio == null:
		return

	stream_exit_code = -1
	var exit_marker_seen := false
	var idle_msec := 0
	while true:
		var line := str(stdio.get_line())
		if not line.is_empty():
			idle_msec = 0
			var marker_idx := line.find("__BBEXT_EXIT__")
			if marker_idx >= 0:
				exit_marker_seen = true
				var code_text := line.substr(marker_idx + "__BBEXT_EXIT__".length()).strip_edges()
				stream_exit_code = int(code_text) if not code_text.is_empty() else 0
			else:
				stream_output_lines.append(line.replace("\r", "").strip_edges())
		elif not stdio.eof_reached():
			# Prevent tight spin when pipe has no full line available yet.
			OS.delay_msec(8)
			idle_msec += 8

			# Some shells don't signal EOF promptly. Once the exit marker was seen,
			# finish after a short inactivity window.
			if exit_marker_seen and idle_msec >= 300:
				break

			# Fallback: if process already ended and output is idle, finish as well.
			if stream_process_pid > 0 and OS.has_method("is_process_running") and not OS.is_process_running(stream_process_pid) and idle_msec >= 120:
				if stream_exit_code < 0:
					stream_exit_code = 0
				break

		if stdio.eof_reached():
			break


## Stops the streaming process
func _stop_streaming_process_state() -> void:
	stream_process_running = false
	stream_process_pid = -1
	stream_process_kind = ""
	stream_exit_code = -1
	stream_output_lines.clear()

	if stream_pipe_thread != null:
		_wait_thread_if_started(stream_pipe_thread)
		stream_pipe_thread = null


func _wait_thread_if_started(thread: Thread) -> void:
	if thread == null:
		return
	if thread.has_method("is_started") and not thread.is_started():
		return
	thread.wait_to_finish()


## Gets output lines from stream
func get_stream_output_lines() -> Array:
	return stream_output_lines.duplicate()


## Returns stream processing type
func get_stream_process_kind() -> String:
	return stream_process_kind


## Clears stream state
func finalize_stream() -> void:
	_stop_streaming_process_state()
