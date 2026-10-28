@tool
class_name EnemyGroupKillActivator
extends Node


@export var enemy_group_path: String = ".."
@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var enabled: bool = true

var activator: Activator
var enemy_group: Node3D


func _func_godot_build_complete() -> void:
	if not enabled:
		return

	activator = Activator.spawn(self)


func _ready() -> void:
	if not enabled:
		return

	if Engine.is_editor_hint():
		return

	if not activator:
		activator = get_node_or_null("Activator") as Activator

	enemy_group = get_node_or_null(enemy_group_path)

	if enemy_group:
		if enemy_group is EnemyGroup:
			enemy_group.finished.connect(_on_finished)


func _on_finished() -> void:
	activator.use()
