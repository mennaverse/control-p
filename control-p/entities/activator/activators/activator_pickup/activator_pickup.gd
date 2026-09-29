@tool
class_name ActivatorPickup
extends Node


@export var object: Node
@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var parsed_triggerable_by: Array[String] = []


func _ready() -> void:
	if Engine.is_editor_hint():
		activator = Activator.spawn(object)
		return

	if "target_names" in object:
		target_names = " ".join(object.target_names)

	if object is Area3D:
		object.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		activator.use()
