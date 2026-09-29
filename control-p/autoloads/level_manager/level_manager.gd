extends Node


signal progress_changed(progress: float)
signal load_finished
signal level_changed(from_restart: bool)


@export var use_sub_threads: bool = false

var scene_id: String = ""
var scene_path: String = ""
var progress: Array[float] = [0.0]
var total_secrets: int = 0
var total_enemies: int = 0
var is_loading_scene: bool = false
var is_level: bool = true

var _from_restart: bool = false


func _ready() -> void:
	set_process(false)
	load_finished.connect(_on_load_finished)


func _process(_delta: float) -> void:
	if not is_loading_scene or scene_path.is_empty():
		return

	var load_status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(scene_path, progress)
	if not progress.is_empty():
		progress_changed.emit(progress[0])

	match load_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			pass
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Invalid resource: %s" % scene_path)
			progress.clear()
			is_loading_scene = false
			set_process(false)
		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Failed to load scene: %s" % scene_path)
			progress.clear()
			is_loading_scene = false
			set_process(false)
		ResourceLoader.THREAD_LOAD_LOADED:
			progress.clear()
			is_loading_scene = false
			set_process(false)
			load_finished.emit()


func change_level(level: String, _is_level: bool = true) -> void:
	DeathScreen.close()
	await Fader.fade_in()
	is_level = _is_level
	_from_restart = false
	var level_path: String = "res://levels/%s/%s.tscn" % [level, level]

	if is_level:
		scene_id = level
		_trigger_load_scene(level_path)
	else:
		scene_id = ""
		_trigger_load_scene(level)


func reload_level(need_to_close: bool = false) -> void:
	if need_to_close:
		await DeathScreen.close()
	_from_restart = true
	_trigger_load_scene(scene_path)


func _on_load_finished() -> void:
	DeathScreen.open()

	get_tree().paused = false
	PlayerManager.can_move = false

	level_changed.emit(_from_restart)
	_enter_scene(scene_path)


func _trigger_load_scene(_scene_path: String) -> void:
	scene_path = _scene_path
	var state: int = ResourceLoader.load_threaded_request(
		_scene_path,
		"",
		use_sub_threads,
		ResourceLoader.CACHE_MODE_IGNORE
	)
	if state == OK:
		is_loading_scene = true
		set_process(true)
	else:
		is_loading_scene = false
		push_error("Failed to start threaded load for scene: %s" % _scene_path)


func _enter_scene(_scene_path: String) -> void:
	var new_scene: PackedScene = ResourceLoader.load_threaded_get(_scene_path)
	if not new_scene:
		push_error("Failed to load scene: %s" % _scene_path)
		_on_new_scene_ready()
		return

	get_tree().change_scene_to_packed(new_scene)
	
	get_tree().root.child_entered_tree.connect(_on_new_scene_node_ready)


func _on_new_scene_node_ready(node: Node) -> void:
	if node.get_parent() != get_tree().root:
		return

	get_tree().root.child_entered_tree.disconnect(_on_new_scene_node_ready)

	if not node.is_node_ready():
		await node.ready

	_on_new_scene_ready()


func _on_new_scene_ready() -> void:
	if is_level:
		print("Entering level: %s" % scene_path)

		total_secrets = 0

		var secrets: Array[Node] = get_tree().get_nodes_in_group(&"secrets")
		for secret in secrets:
			if secret is SecretTrigger:
				total_secrets += 1

		total_enemies = get_tree().get_node_count_in_group(&"enemies")

		_link_activators_to_activatables()

	await Fader.fade_out()
	DeathScreen.hide()

	PlayerManager.can_move = true


func _link_activators_to_activatables() -> void:
	var activators: Array[Node] = get_tree().get_nodes_in_group(&"activators")
	var activatables: Array[Node] = get_tree().get_nodes_in_group(&"activatables")
	
	for activator in activators:
		if activator is Activator:
			var targets: PackedStringArray = activator.target_names.split(" ")
			var filtered_activatables: Array[Node] = activatables.filter(
				func(a: Node) -> bool:
					if not "target_names" in a:
						push_error("Activatable node %s does not have a target_names property." % a.name)
						return false

					var a_target_names: Array[String] = a.target_names

					for target: String in targets:
						for a_target_name in a_target_names:
							if a_target_name == target.strip_edges():
								return true

					for a_target_name in a_target_names:
						if targets.find(a_target_name.strip_edges()) > -1:
							return true

					return false
			)

			activator.targets.append_array(filtered_activatables)

			if activator.targets.is_empty():
				push_warning("Unused activator: %s" % activator.get_parent().name)

			activator.restore_state()
		else:
			push_error("Non-activator node in activators group: %s" % activator.name)
