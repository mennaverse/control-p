extends Node


func get_audio(first_key: NodePath, ...args: Array) -> AudioReference:
	var current: Node = self
	args.push_front(first_key)
	
	for key: NodePath in args:
		if not current.has_node(key):
			push_error("AudioReferences invalid path: %s" % key)
			return null
		
		current = current.get_node(key)
	
	if current is AudioReference:
		return current
	
	push_error("Node is not an Audio resource")
	return null


func get_audio_by_path(path: StringName) -> AudioReference:
	var current: Node = self
	var keys: PackedStringArray = path.split("/")
	
	for key: String in keys:
		if not current.has_node(key):
			push_error("AudioReferences invalid path: %s" % key)
			return null
		
		current = current.get_node(key)
	
	if current is AudioReference:
		return current
	
	push_error("Node is not an Audio resource")
	return null
