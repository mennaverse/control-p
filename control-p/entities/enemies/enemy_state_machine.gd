class_name EnemyStateMachine
extends Node


@export var enemy: EnemyBase

var current_state: EnemyStateNode = null


func change_state(state_script: Script) -> void:
	if current_state:
		current_state._exit()
	
	current_state = enemy.state_map.get(state_script, DisabledState)
	current_state._enter()
