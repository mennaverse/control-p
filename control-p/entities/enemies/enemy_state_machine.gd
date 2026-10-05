class_name EnemyStateMachine
extends Node


@export var enemy: Node3D

var current_state: EnemyStateNode = null


func _ready() -> void:
	for child in get_children():
		if child is EnemyStateNode:
			child._setup(self)


func change_state(state: StringName) -> void:
	if current_state:
		enemy.base.blackboard.set("last_state", current_state.name.to_snake_case())
		current_state._exit()
	current_state = enemy.base.state_map.get(state.to_snake_case(), null) as EnemyStateNode
	if current_state:
		current_state._enter()
