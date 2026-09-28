class_name EnemyGroupKillActivator
extends Node


@export var enemy_group_path: String = ".."
@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var enabled: bool = true

var activator: Activator
var enemy_group: EnemyGroup


func _ready() -> void:
	if not enabled:
		return

	enemy_group = get_node_or_null(enemy_group_path)

	activator = Activator.spawn(self)
	if enemy_group:
		enemy_group.finished.connect(_on_finished)


func _on_finished() -> void:
	activator.use()

