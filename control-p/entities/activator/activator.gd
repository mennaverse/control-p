class_name Activator
extends Node


var one_shot: bool = true
var parsed_targets: Array[String] = []
var parsed_params: Array[String] = []
var activated: bool = false
var parent: CollisionObject3D

var anim: AnimationPlayer


func _ready() -> void:
	parent = get_parent()
	anim = parent.get_node_or_null("Model/AnimationPlayer")
	
	if anim:
		anim.play("idle")


func parse(targets: String, params: String = "", _one_shot: bool = true) -> void:
	if not targets.is_empty():
		parsed_targets.append_array(targets.split(" "))
	
	if not params.is_empty():
		parsed_params.append_array(params.split(" "))
	
	one_shot = _one_shot


func use(_player: PlayerComponent = null) -> void:
	if activated and one_shot:
		return
	
	for target in parsed_targets:
		activate_target(target)
	
	activated = true
	if anim:
		anim.play("activation")


func activate_target(target_name: String) -> void:
	var nodes: Array[Node] = get_tree().get_nodes_in_group("activatables")
	
	for node in nodes:
		if node.target_name == target_name:
			if node.has_method("_activate"):
				node._activate(self)
