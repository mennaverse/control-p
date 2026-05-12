@tool
class_name EnemyBase
extends CharacterBody3D


@export_category("Properties")
@export var initial_state: StringName = &"idle"

@export_category("Actions")
@export_tool_button("Setup State Map", "Callable")
var setup_state_map_button: Callable = _setup_state_map

@export_category("Settings")
@export var order: int

@export_category("References")
@export var enemy_type: EnemyType
@export var model: Node3D
@export var animation_player: AnimationPlayer
@export var collisions: Array[CollisionShape3D] = []
@export var nav_agent_path: NodePath
@export var nav_agent: NavigationAgent3D
@export var health: HealthComponent
@export var status_effect: StatusEffectComponent
@export var state_machine: EnemyStateMachine
@export var appear_particles: GPUParticles3D
@export var appear_timer: Timer
@export var state_map: Dictionary[StringName, EnemyStateNode] = {}

var blackboard: Dictionary = {}
var player: Player
var enabled: bool = false:
	set(value):
		enabled = value
		for collision in collisions:
			collision.disabled = not value
		if value:
			_try_acquire_player()
			change_state(initial_state)
			show()
		else:
			hide()


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	
	nav_agent = get_node_or_null(nav_agent_path)
	
	if (
			get_parent() is EnemyGroup
			or get_parent() is FuncGodotMap
			or get_tree().root == self
	):
		return
	
	if get_parent() is Node3D:
		var parent: Node3D = get_parent()
		parent.set_script(EnemyGroup)
		if parent is EnemyGroup:
			parent._ready()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	appear_timer.timeout.connect(_on_appear_timer_timeout)
	health.died.connect(_on_death)
	# TODO: remove this
	# set_deferred("enabled", true)


func change_state(state: StringName) -> void:
	state_machine.change_state(state)


func _on_death() -> void:
	enabled = false
	queue_free()


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	var damage_rules: Array[BulletDamageRule] = bullet.current_type.damage_rules.filter(
		func(r: BulletDamageRule) -> bool:
			return r.enemy_type == null or r.enemy_type == enemy_type
	)

	for rule in damage_rules:
		health.take_damage(rule.calculate_damage() * bullet.reflected_damage_multiplier)

	bullet.confirm_hit()


func shot(bullet: Bullet) -> void:
	health.take_damage(bullet.current_type.get_damage_for_enemy(enemy_type))


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_appear_timer_timeout() -> void:
	enabled = true
	appear_particles.restart()


func is_player_nearby() -> bool:
	if not player:
		return false
	var distance: float = global_position.distance_to(player.global_position)
	return distance <= enemy_type.detection_radius


func _setup_state_map() -> void:
	state_map.clear()
	for state in state_machine.get_children():
		if state is EnemyStateNode:
			print("Setting up state: ", state.state_resource.name)
			state_map[state.state_resource.name] = state

	print("State map for ", name, " set up.")
	notify_property_list_changed()
