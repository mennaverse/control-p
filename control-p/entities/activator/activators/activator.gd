class_name Activator
extends Node


@export var one_shot: bool = true
@export var target_names: String = ""
@export var parsed_params: Array[String] = []
@export var already_activated: bool = false
var parent: CollisionObject3D

var targets: Array[Node] = []
var anim: AnimationPlayer


func _ready() -> void:
	add_to_group(&"activators")
	
	parent = get_parent()
	anim = parent.get_node_or_null("Model/AnimationPlayer")
	
	if anim:
		anim.play("idle")
	


func parse(_targets: String, _params: String = "", _one_shot: bool = true) -> void:
	one_shot = _one_shot


func use(_player: Player = null) -> void:
	if already_activated and one_shot:
		return
	
	activate_targets()
	
	already_activated = true
	if anim:
		anim.play("activation")


func activate_targets() -> void:
	for node in targets:
		node._activate(self)
