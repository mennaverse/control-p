@tool
class_name EnemyBase
extends CharacterBody3D


@export_category("Settings")
@export var order: int
@export var shooting_muzzles: Node3D
@export_category("References")
@export var enemy_type: EnemyType
@export var model: Node3D
@export var collision: CollisionShape3D
@export var nav_agent_path: NodePath
@export var nav_agent: NavigationAgent3D
@export var health: HealthComponent
@export var status_effect: StatusEffectComponent
@export var state_machine: EnemyStateMachine
@export var appear_particles: GPUParticles3D
@export var appear_timer: Timer
@export var state_map: Dictionary[Script, EnemyState] = {}

var player: Player
var enabled: bool = true:
	set(value):
		enabled = value
		collision.disabled = not value
		if value:
			_try_acquire_player()
			show()
		else:
			hide()


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	
	nav_agent = get_node_or_null(nav_agent_path)
	
	if enemy_type:
		for state in enemy_type.states:
			state_map[state.get_script()] = state.duplicate_deep()
	
	if (
			get_parent() is EnemyGroup
			or get_parent() is FuncGodotMap
			or get_tree().root == self
	):
		return
	
	if get_parent() is Node3D:
		var parent: Node3D = get_parent()
		parent.set_script(EnemyGroup)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	appear_timer.timeout.connect(_on_appear_timer_timeout)


func change_state(state_class: Script) -> void:
	state_machine.change_state(state_class)


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_appear_timer_timeout() -> void:
	enabled = true
	appear_particles.restart()
