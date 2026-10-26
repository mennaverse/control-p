@tool
class_name ActivatorPickup
extends Node


@export var object: Node
@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var parsed_triggerable_by: Array[String] = []


func _func_godot_build_complete(obj: Node) -> void:
	if "emitters" in obj:
		emitters = obj.emitters
	activator = Activator.spawn(obj)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if not activator:
		activator = get_parent().get_node_or_null("Activator") as Activator

	if object is Area3D:
		object.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		activator.use()

		if object.activate_audio:
			AudioManager.play_audio(object.activate_audio)

		if object.has_method("set_picked_up"):
			object.set_picked_up()

		object.queue_free()
