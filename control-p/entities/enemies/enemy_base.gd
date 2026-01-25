@tool
class_name EnemyBase
extends CharacterBody3D


@export var enemy_type: EnemyType
@export var model: Node3D
@export var collision: CollisionShape3D
@export var nav_agent_path: NodePath
@export var nav_agent: NavigationAgent3D
@export var health: HealthComponent
@export var state_machine: EnemyStateMachine
@export var appear_timer: Timer
@export var state_map: Dictionary[Script, EnemyState] = {}

var enabled: bool = true:
	set(value):
		enabled = value
		if value:
			show()
		else:
			hide()


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	
	nav_agent = get_node_or_null(nav_agent_path)
	
	for state in enemy_type.states:
		state_map[state.get_script()] = state.duplicate_deep()
	
	if get_parent() is EnemyGroup or get_parent() is FuncGodotMap:
		return
	
	var parent: Node3D = get_parent()
	parent.set_script(EnemyGroup)
	if parent is EnemyGroup:
		# TODO: join activator with activatables in a better way
		pass


func change_state(state_class: Script) -> void:
	state_machine.change_state(state_class)


func _on_appear_timer_timeout() -> void:
	enabled = true
