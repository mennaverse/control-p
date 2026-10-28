@tool
class_name EnemyBase
extends Node


const DAMAGE_LABEL_OFFSET: float = 0.2
const DAMAGE_LABEL_DURATION: float = 0.6


@export_category("Properties")
@export var initial_state: StringName = &"idle"

@export_category("Settings")
@export var order: int
@export var diffs: Array[String] = []
@export var parried_damage: float = 10.0
@export var damage_rules: Array[BulletDamageRule] = []
@export var blackboard: Dictionary = {}

@export_category("References")
@export var group: Node
@export var model: Node3D
@export var collisions: Array[CollisionShape3D] = []
@export var health: HealthComponent
@export var state_machine: EnemyStateMachine
@export var appear_particles: GPUParticles3D
@export var appear_timer: Timer
@export var damage_label_scene: PackedScene

var state_map: Dictionary[StringName, EnemyStateNode] = {}
var player: Player
var enabled: bool = false:
	set(value):
		enabled = value
		for collision in collisions:
			collision.disabled = not value
		if value:
			_try_acquire_player()
			change_state(initial_state)
			model.show()
		else:
			model.hide()
var appear_audio: AudioReference


func set_parent_group(group_node: Node) -> void:
	if not Engine.is_editor_hint():
		return

	if (
			group_node is EnemyGroup
			or group_node is FuncGodotMap
			or group_node == get_tree().root
			or group_node == get_tree().current_scene
	):
		return
	
	if group_node is Node3D:
		group_node.set_script(EnemyGroup)
		if group_node is EnemyGroup:
			group_node._ready()


func set_rotation_from_angles(angles: Vector3) -> void:
	get_parent().rotation = Vector3(
			deg_to_rad(angles.x),
			deg_to_rad(angles.y),
			deg_to_rad(angles.z)
	)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if health:
		var multiplier: float = DifficultyManager.difficulty_info.get(
				DifficultyManager.ENEMY_HEALTH,
				1.0
		)
		health.max_health = health.max_health * multiplier
		health.initial_health = health.initial_health * multiplier

	for child in state_machine.get_children():
		if child is EnemyStateNode:
			state_map[child.name.to_snake_case()] = child

	appear_timer.timeout.connect(_on_appear_timer_timeout)

	appear_audio = AudioReferences.get_audio(
		AudioPath.ENEMY,
		AudioPath.APPEAR
	)


func show_damage_label(bullet: Bullet, amount: float) -> void:
	if not damage_label_scene:
		return

	var label: Label3D = damage_label_scene.instantiate()
	add_sibling(label)
	label.global_position = bullet.global_position
	label.text = str(int(amount))

	var tween: Tween = create_tween()
	tween.tween_property(label, "global_position:y", DAMAGE_LABEL_OFFSET, DAMAGE_LABEL_DURATION) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT) \
		.as_relative()

	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 0.0, DAMAGE_LABEL_DURATION).from(1.0)
	tween.tween_property(label, "outline_modulate:a", 0.0, DAMAGE_LABEL_DURATION).from(1.0)
	tween.tween_callback(label.queue_free) \
		.set_delay(DAMAGE_LABEL_DURATION * 2.0)


func change_state(state: StringName) -> void:
	state_machine.change_state(state.to_snake_case())


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_appear_timer_timeout() -> void:
	enabled = true
	appear_particles.restart()

	var enemy_parent: Node3D = get_parent() as Node3D
	if not enemy_parent:
		return

	AudioManager.play_audio(appear_audio)


func die() -> void:
	player.shake_camera(0.1, 0.2, false)
	enabled = false
