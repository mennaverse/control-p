@tool
class_name BossBase
extends CharacterBody3D


@export_category("Properties")
@export var target_name: StringName = "boss"
@export var initial_state: StringName = &"idle"

@export_category("Actions")
@export_tool_button("Setup State Map", "Callable")
var setup_state_map_button: Callable = _setup_state_map

@export_category("References")
@export var enemy_type: EnemyType
@export var model: Node3D
@export var nav_agent: NavigationAgent3D
@export var health: HealthComponent
@export var status_effect: StatusEffectComponent
@export var state_machine: BossStateMachine
@export var explosion_player: ExplosionPlayer
@export var colliders: Array[CollisionShape3D] = []
@export var weak_point_areas: Array[WeakPointArea] = []
@export var vulnerable_particles: Array[GPUParticles3D] = []
@export var state_map: Dictionary[StringName, BossStateNode] = {}

var blackboard: Dictionary[String, Variant] = {}
var player: Player
var enabled: bool = false:
	set(value):
		enabled = value
		if value:
			_try_acquire_player()
			show()
		else:
			_disable_collisions()

@onready var animation_player: AnimationPlayer = model.find_child("AnimationPlayer")


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	health.died.connect(_on_death)


func _activate(_activator: Activator) -> void:
	enabled = true
	if animation_player.has_animation(&"appear"):
		animation_player.play(&"appear")
	else:
		change_state(initial_state)


func set_vulnerability_particles(active: bool) -> void:
	for particles in vulnerable_particles:
		if active:
			particles.emitting = true
		else:
			particles.emitting = false


func set_vulnerable(vulnerable: bool) -> void:
	for area in weak_point_areas:
		area.vulnerable = vulnerable


func change_state(state: StringName) -> void:
	state_machine.change_state(state)


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_death() -> void:
	pass


func _disable_collisions() -> void:
	for collider in colliders:
		collider.disabled = true


func _setup_state_map() -> void:
	state_map.clear()
	for state in state_machine.get_children():
		if state is BossStateNode:
			print("Setting up state: ", state.state_resource.name)
			state_map[state.state_resource.name] = state

	print("State map for ", name, " set up.")
	notify_property_list_changed()
