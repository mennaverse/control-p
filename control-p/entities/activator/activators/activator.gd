class_name Activator
extends Node


@export var one_shot: bool = true
@export var target_names: String = ""
@export var parsed_params: Array[String] = []
@export var already_activated: bool = false

var parent: CollisionObject3D
var targets: Array[Node] = []


static func spawn(node: Node) -> Activator:
	var activator: Activator = Activator.new()
	
	if "target_names" in node:
		activator.target_names = node.target_names
	else:
		push_warning("no target_names in %s" % node.name)
	
	if "one_shot" in node:
		activator.one_shot = node.one_shot
	else:
		push_warning("no one_shot in %s" % node.name)
	
	activator.add_to_group(&"activators")
	node.add_child.call_deferred(activator)
	
	return activator


func _ready() -> void:
	add_to_group(&"activators")
	
	parent = get_parent()


func use(_player: Player = null) -> bool:
	if already_activated and one_shot:
		return false
	
	activate_targets()
	
	already_activated = true
	return true


func activate_targets() -> void:
	for node in targets:
		node._activate(self)
