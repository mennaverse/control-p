class_name EnemyStateMachine
extends Node


@export var enemy: EnemyBase

var current_state: EnemyStateNode = null


func _ready() -> void:
	for child in get_children():
		if child is EnemyStateNode:
			child._setup(enemy, child.state_resource)


func change_state(state: StringName) -> void:
	if current_state:
		current_state._exit()
	
	current_state = enemy.state_map.get(state, null)
	if current_state:
		current_state._enter()
