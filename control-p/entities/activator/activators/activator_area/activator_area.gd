class_name ActivatorArea
extends Area3D


@export var triggerable_by_target_name: String
@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var parsed_triggerable_by: Array[String] = []


func _ready() -> void:
	activator = Activator.new()
	activator.target_names = target_names
	activator.one_shot = one_shot
	activator.add_to_group("activators")
	add_child.call_deferred(activator)
	
	if not triggerable_by_target_name.is_empty():
		parsed_triggerable_by.append_array(triggerable_by_target_name.split(" "))
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if "target_name" in body and body.target_name in parsed_triggerable_by:
		activator.use()
