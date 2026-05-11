class_name EnemyStateMachine
extends Node


@export var enemy: EnemyBase

var current_state: EnemyStateNode = null


func _ready() -> void:
	for child in get_children():
		if child is EnemyStateNode:
			child._setup(enemy)


func change_state(state: StringName) -> void:
	if current_state:
		enemy.blackboard.set("last_state", current_state.state_resource.name)
		current_state._exit()
	
	current_state = enemy.state_map.get(state, null)
	if current_state:
		current_state._enter()
