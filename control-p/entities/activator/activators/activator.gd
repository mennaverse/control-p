@tool
class_name Activator
extends Node


signal activated
signal state_restored


@export var display_name: String = "Activator"
@export var one_shot: bool = true
@export var emitters: String = ""
@export var parsed_params: Array[String] = []
@export var already_activated: bool = false
@export var targets: Array[Node] = []

static var activator_scene: PackedScene = preload("uid://cjbm3vcam5uhr")


static func spawn(node: Node, parent: Node = node) -> Activator:
	var activator: Activator = activator_scene.instantiate()

	Activator.config(activator, node)

	activator.name = "Activator"
	parent.add_child(activator)
	activator.owner = parent.get_owner() if parent.get_owner() else parent

	return activator


static func config(activator: Activator, node: Node) -> void:
	if "emitters" in node:
		activator.emitters = node.emitters
	else:
		push_warning("no emitters in %s" % node.name)

	if "one_shot" in node:
		activator.one_shot = node.one_shot
	else:
		push_warning("no one_shot in %s" % node.name)

	if "params" in node:
		activator.parse_params(node.params)


func _ready() -> void:
	add_to_group(&"activators", true)


func parse_params(_params: String) -> void:
	parsed_params.clear()

	for part in _params.split(" ", false):
		parsed_params.append(part)


func restore_state() -> void:
	if one_shot and PlayerManager.checkpoint:
		already_activated = _has_restored_event()

	if already_activated:
		_restore_targets()

	state_restored.emit()


func can_activate() -> bool:
	if not one_shot or not already_activated:
		return true

	return has_pending_enemy_groups()


func has_pending_enemy_groups() -> bool:
	for target in targets:
		if is_instance_valid(target) and _is_pending_enemy_group(target):
			return true

	return false


func use(_player: Player = null) -> bool:
	if not can_activate():
		return false

	activate_targets()
	_register_event()

	already_activated = true
	activated.emit()

	return true


func activate_targets() -> void:
	for target in targets:
		if not is_instance_valid(target) or _is_defeated_enemy_group(target):
			continue

		target._activate(self)


func _register_event() -> void:
	if not one_shot:
		return

	for target in targets:
		if not is_instance_valid(target) or target is EnemyGroup:
			continue

		for target_name: String in target.receivers_array:
			if not target_name.is_empty() and not PlayerManager.triggered_events.has(target_name):
				PlayerManager.triggered_events.append(target_name)


func _has_restored_event() -> bool:
	for target in targets:
		if not is_instance_valid(target) or target is EnemyGroup:
			continue

		for target_name: String in target.receivers_array:
			if not target_name.is_empty() and PlayerManager.checkpoint.triggered_events.has(target_name):
				return true

	return false


func _restore_targets() -> void:
	for target in targets:
		if not is_instance_valid(target) or not target.has_method("_on_activator_restored"):
			continue

		target._on_activator_restored(self)


func _is_defeated_enemy_group(target: Node) -> bool:
	for receiver: String in target.receivers:
		if not receiver.is_empty() and PlayerManager.enemy_groups_defeated.has(receiver):
			return true

	return (
		target
		and target is EnemyGroup
		and not target.receivers.is_empty()
		and PlayerManager.enemy_groups_defeated.has(target.receivers)
	)


func _is_pending_enemy_group(target: Node) -> bool:
	return target and target is EnemyGroup and not _is_defeated_enemy_group(target)
