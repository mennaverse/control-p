class_name BreakableActivator
extends Node


@export var object: Node3D
@export var target_names: String
@export var params: String
@export var one_shot: bool = true

var activator: Activator
var parsed_triggerable_by: Array[String] = []


func _ready() -> void:
	activator = Activator.spawn(self)
	
	for target in activator.targets:
		if (
			"target_name" in target
			and not target.target_name.is_empty()
			and PlayerManager.checkpoint
			and PlayerManager.checkpoint.triggered_events.has(target.target_name)
		):
			activator.use()
			object.queue_free()
			return

	if object and object.has_signal("broken"):
		object.broken.connect(_on_broken)
	else:
		push_error("BreakableActivator: Object does not have a 'broken' signal or is not assigned.")


func _on_broken() -> void:
	activator.use()

