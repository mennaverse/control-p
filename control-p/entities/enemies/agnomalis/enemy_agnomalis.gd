@tool
class_name EnemyAgnomalis
extends Node3D


@export var base: EnemyBase
@export var animation_player: AnimationPlayer


func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	FuncGodotUtils.apply_properties(entity_properties, base)


func _func_godot_build_complete() -> void:
	FuncGodotUtils.build_complete(get_parent(), base)
