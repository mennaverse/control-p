extends Node


signal progress_changed(progress: float)
signal load_finished()

@export var use_sub_threads: bool = true

var scene_path: String = ""
var progress: Array[float] = []
var discovered_secrets: int = 0
var total_secrets: int = 0
var total_enemies: int = 0
var is_loading_scene: bool = false


func _ready() -> void:
	load_finished.connect(_transition_to_level)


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


func change_level(level: String) -> void:
	await Fader.fade_in()
	_trigger_load_scene("res://levels/" + level + ".tscn")


func enter_level() -> void:
	var secrets: Array[Node] = get_tree().current_scene.find_children("*secret*", "Area3D")
	for secret in secrets:
		if secret is SecretTrigger:
			total_secrets += 1
			secret.discovered.connect(_on_secret_discovered)
	
	total_enemies = get_tree().get_node_count_in_group(&"enemies")
	
	_link_activators_to_activatables()
	
	PlayerManager.can_move = true


func _transition_to_level() -> void:
	_load_scene(scene_path)
	await Fader.fade_out()

	enter_level()


func _trigger_load_scene(_scene_path: String) -> void:
	scene_path = _scene_path
	var state: int = ResourceLoader.load_threaded_request(_scene_path, "", use_sub_threads)
	if state == OK:
		is_loading_scene = true
		set_process(true)
	else:
		is_loading_scene = false
		push_error("Failed to start threaded load for scene: %s" % _scene_path)


func _load_scene(_scene_path: String) -> void:
	var new_scene: PackedScene = ResourceLoader.load_threaded_get(_scene_path)
	if new_scene:
		get_tree().change_scene_to_packed(new_scene)
	else:
		push_error("Failed to load scene: %s" % _scene_path)


func _link_activators_to_activatables() -> void:
	var activators: Array[Node] = get_tree().get_nodes_in_group(&"activators")
	var activatables: Array[Node] = get_tree().get_nodes_in_group(&"activatables")
	
	for activator in activators:
		if activator is Activator:
			var targets: PackedStringArray = activator.target_names.split(" ")
			var filtered_activatables: Array[Node] = activatables.filter(
				func(a: Node) -> bool:
					for target in targets:
						if a.name.contains(target):
							return true
					
					return (
						"target_name" in a
						and a.target_name in targets
					)
			)
			
			activator.targets.append_array(filtered_activatables)
			
			if activator.targets.is_empty():
				push_warning("Unused activator: %s" % activator.get_parent().name)
		else:
			push_error("Non-activator node in activators group: %s" % activator.name)


func _on_secret_discovered() -> void:
	discovered_secrets += 1
