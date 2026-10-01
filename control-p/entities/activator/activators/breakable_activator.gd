@tool
class_name BreakableActivator
extends Node


@export var object: Node3D
@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var enabled: bool = false
@export var activator: Activator


static func spawn(node: Node) -> BreakableActivator:
	var instance: BreakableActivator = BreakableActivator.new()
	instance.name = "BreakableActivator"
	node.add_child(instance)
	instance.owner = node.owner
	instance.enabled = true

	if "emitters" in node:
		instance.emitters = node.emitters

	return instance


func _func_godot_apply_properties(_properties: Dictionary) -> void:
	if enabled:
		activator = Activator.spawn(self, get_parent())


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if not enabled:
		return

	if not activator and get_parent():
		activator = get_parent().get_node_or_null("Activator") as Activator

	if not activator:
		push_error("BreakableActivator: no Activator assigned, nothing will be triggered.")
		return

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
