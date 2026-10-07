@tool
class_name BossBase
extends CharacterBody3D


signal changed_phase(new_phase: int)


@export_category("Properties")
@export var title_name: String = "Boss"
@export var receivers: String = "boss"
@export var receivers_array: Array[String] = ["boss"]
@export var initial_state: StringName = &"idle"
@export var phases: int = 2
@export var upgrade_spawn_offset: Vector3 = Vector3(0, 1.5, 0)

@export_category("References")
@export var upgrade_scene: PackedScene
@export var model: Node3D
@export var animation_player: AnimationPlayer
@export var health: HealthComponent
@export var status_effect: StatusEffectComponent
@export var state_machine: BossStateMachine
@export var explosion_player: ExplosionPlayer
@export var colliders: Array[CollisionShape3D] = []
@export var weak_point_areas: Array[WeakPointArea] = []
@export var vulnerable_particles: Array[GPUParticles3D] = []

var state_map: Dictionary[StringName, BossStateNode] = {}
var spawn_position: Vector3 = Vector3.ZERO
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
			model.hide()

var _shake_origin: Vector3 = Vector3.ZERO
var _shake_duration: float = 0.0
var _shake_intensity: float = 0.0
var _shake_time_left: float = 0.0


func _func_godot_apply_properties(properties: Dictionary) -> void:
	if properties.has("receivers"):
		receivers = properties["receivers"]
		receivers_array.clear()
		receivers_array.append_array(receivers.split(" ", false))


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	for child in state_machine.get_children():
		if child is BossStateNode:
			child._setup(state_machine)
			state_map[child.name.to_snake_case()] = child

	spawn_position = position

	if model:
		_shake_origin = model.position

	blackboard.set("phase", 1)
	health.died.connect(_on_death)

	var has_triggered_event: bool = false
	for receiver in receivers_array:
		if PlayerManager.triggered_events.has(receiver):
			has_triggered_event = true
			break

	if has_triggered_event:
		queue_free()
		return


func _process(delta: float) -> void:
	if not enabled:
		return

	if _shake_time_left > 0.0 and model:
		_shake_time_left -= delta

		var t: float = _shake_time_left / _shake_duration
		var strength: float = _shake_intensity * t
		var offset: Vector3 = Vector3(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0),
			0.0
		) * strength

		model.position = _shake_origin + offset
	elif model and model.position != _shake_origin:
		model.position = _shake_origin


func _activate(_activator: Activator) -> void:
	var bosses: Array[BossBase] = []

	for boss in get_tree().get_nodes_in_group(&"bosses"):
		if boss.enabled:
			return

		boss.enabled = true
		bosses.append(boss)

	PlayerManager.boss_entered.emit(bosses)

	for boss in bosses:
		if boss.animation_player.has_animation(&"appear"):
			boss.animation_player.play(&"appear")
		else:
			boss.change_state(initial_state)


func set_vulnerability_particles(active: bool) -> void:
	for particles in vulnerable_particles:
		if active:
			particles.emitting = true
		else:
			particles.emitting = false


func set_vulnerable(vulnerable: bool) -> void:
	for area in weak_point_areas:
		area.vulnerable = vulnerable


func change_phase(new_phase: int) -> void:
	blackboard.set("phase", new_phase)
	changed_phase.emit(new_phase)


func change_state(state: StringName) -> void:
	state_machine.change_state(state.to_snake_case())


func shake(duration: float = 0.12, intensity: float = 0.05) -> void:
	if not model:
		print("Cannot shake boss without a model.")
		return

	_shake_origin = model.position
	_shake_duration = max(duration, 0.001)
	_shake_intensity = max(intensity, 0.0)
	_shake_time_left = _shake_duration


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_death() -> void:
	PlayerManager.boss_died.emit(self)


func spawn_upgrade(pos: Vector3) -> void:
	if not upgrade_scene:
		push_warning("Boss upgrade scene is not configured.")
		return

	var spawn_pos: Vector3 = pos + upgrade_spawn_offset
	if not spawn_pos.is_finite():
		push_warning("Invalid spawn position for boss upgrade.")
		return

	var parent_node: Node = get_parent()
	if not parent_node:
		push_warning("Cannot spawn boss upgrade without a parent node.")
		return

	var instance: Node = upgrade_scene.instantiate()
	if instance is not Node3D:
		push_error("Boss upgrade scene root must extend Node3D.")
		instance.queue_free()
		return

	var upgrade_instance: Node3D = instance as Node3D
	upgrade_instance.position = spawn_pos
	parent_node.add_child.call_deferred(upgrade_instance)


func _disable_collisions() -> void:
	for collider in colliders:
		collider.disabled = true
