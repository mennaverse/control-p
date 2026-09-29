@tool
class_name ActivatorPickup
extends Node


@export var object: Node
@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var parsed_triggerable_by: Array[String] = []


func _func_godot_build_complete() -> void:
	if "emitters" in object:
		emitters = object.emitters
	activator = Activator.spawn(self)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if object is Area3D:
		object.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		activator.use()
