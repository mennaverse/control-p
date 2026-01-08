class_name Activator
extends Node3D


@export var targets: String
@export var params: String
@export var one_shot: bool = true

var parsed_targets: Array[String] = []
var parsed_params: Array[String] = []
var activated: bool = false

@onready var anim: AnimationPlayer = $Model/AnimationPlayer


func _ready() -> void:
	anim.play("idle")
	
	if not targets.is_empty():
		parsed_targets.append_array(targets.split(" "))
	
	if not params.is_empty():
		parsed_params.append_array(params.split(" "))


func use(_player: PlayerComponent) -> void:
	if activated and one_shot:
		return
	
	for target in parsed_targets:
		_activate_target(target)
	
	activated = true
	anim.play("activation")


func _activate_target(target_name: String) -> void:
	var nodes: Array[Node] = get_tree().get_nodes_in_group("activatables")
	
	for node in nodes:
		if node.has_method("_activate"):
			if node.target_name == target_name:
				node._activate(self)
