class_name BossStateMachine
extends Node


@export var boss: BossBase
var current_state: BossStateNode = null


func _ready() -> void:
	for child in get_children():
		if child is BossStateNode:
			child._setup(self)


func change_state(state: StringName) -> void:
	if current_state:
		boss.blackboard.set("last_state", current_state.name.to_snake_case())
		current_state._exit()
	current_state = boss.state_map.get(state.to_snake_case(), null) as BossStateNode
	if current_state:
		current_state._enter()
	else:
		push_warning("Moving to inexistent state: %s" % state.to_snake_case())
