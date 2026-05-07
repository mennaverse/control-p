class_name BossStateMachine
extends Node


@export var boss: BossBase

var current_state: BossStateNode = null


func _ready() -> void:
	for child in get_children():
		if child is BossStateNode:
			child._setup(boss, child.state_resource)


func change_state(state: StringName) -> void:
	if current_state:
		boss.blackboard.set("last_state", current_state.state_resource.name)
		current_state._exit()
	
	current_state = boss.state_map.get(state, null)
	if current_state:
		current_state._enter()
