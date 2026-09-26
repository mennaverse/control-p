class_name BreakableActivator
extends Node


@export var object: Node3D
@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var enabled: bool = false

var activator: Activator
var parsed_triggerable_by: Array[String] = []


func _ready() -> void:
	if not enabled:
		return

	activator = Activator.spawn(self)
	activator.state_restored.connect(_on_state_restored)
	
	if object and object.has_signal("broken"):
		object.broken.connect(_on_broken)
	else:
		push_error("BreakableActivator: Object does not have a 'broken' signal or is not assigned.")


func _on_state_restored() -> void:
	if object and object.has_method("_on_activator_restored"):
		object._on_activator_restored(activator)


func _on_broken() -> void:
	activator.use()
