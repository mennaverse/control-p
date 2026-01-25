@tool
class_name EnemyBase
extends CharacterBody3D


@export var enemy_type: EnemyType
@export var model: Node3D
@export var collision: CollisionShape3D
@export var nav_agent_path: NodePath
@export var nav_agent: NavigationAgent3D
@export var state_machine: EnemyStateMachine
@export var state_map: Dictionary[Script, EnemyState] = {}

var enabled: bool = true


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	
	nav_agent = get_node_or_null(nav_agent_path)
	
	for state in enemy_type.states:
		state_map[state.get_script()] = state.duplicate_deep()


func change_state(state_class: Script) -> void:
	state_machine.change_state(state_class)
