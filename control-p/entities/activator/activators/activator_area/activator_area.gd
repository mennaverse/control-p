@tool
class_name ActivatorArea
extends Area3D


@export var triggerable_by_target_name: String
@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var parsed_triggerable_by: Array[String] = []


func _func_godot_build_complete() -> void:
	collision_layer = Consts.NAVIGATION_IGNORE_LAYER + Consts.PLAYER_LAYER + Consts.ENEMY_LAYER
	collision_mask = Consts.NAVIGATION_IGNORE_LAYER + Consts.PLAYER_LAYER + Consts.ENEMY_LAYER
	activator = Activator.spawn(self)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	if not activator:
		activator = get_node_or_null("Activator") as Activator

	if not triggerable_by_target_name.is_empty():
		parsed_triggerable_by.append_array(
			triggerable_by_target_name.split(" ")
		)
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if "receivers_array" in body:
		for receiver: String in body.receivers_array:
			if receiver in parsed_triggerable_by:
				activator.use()
				break
