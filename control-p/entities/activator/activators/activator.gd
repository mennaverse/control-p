class_name Activator
extends Node


@export var one_shot: bool = true
@export var target_names: String = ""
@export var parsed_params: Array[String] = []
@export var already_activated: bool = false

var targets: Array[Node] = []


static func spawn(node: Node) -> Activator:
	var activator: Activator = Activator.new()

	if "target_names" in node:
		activator.target_names = node.target_names
	else:
		push_warning("no target_names in %s" % node.name)

	if "one_shot" in node:
		activator.one_shot = node.one_shot
	else:
		push_warning("no one_shot in %s" % node.name)

	activator.add_to_group(&"activators")
	node.add_child.call_deferred(activator)

	return activator


func _ready() -> void:
	add_to_group(&"activators")

	if PlayerManager.checkpoint and one_shot:
		for target in targets:
			var is_enemy_group: bool = target is EnemyGroup
			var target_name: String = target.target_name if "target_name" in target else ""
			if is_enemy_group and PlayerManager.checkpoint.enemy_groups_defeated.has(target_name):
				already_activated = true
			elif not is_enemy_group and PlayerManager.checkpoint.triggered_events.has(target_name):
				already_activated = true


func check_already_activated() -> void:
	for target in targets:
		if (
			"target_name" in target
			and not target.target_name.is_empty()
			and PlayerManager.checkpoint
			and PlayerManager.checkpoint.triggered_events.has(target.target_name)
		):
			use()
			return


func use(_player: Player = null) -> bool:
	if already_activated and one_shot:
		return false

	activate_targets()
	if one_shot:
		for target in targets:
			if (
					target is EnemyGroup
					and not PlayerManager.enemy_groups_defeated.has(target.target_name)
			):
				PlayerManager.triggered_events.append(target.target_name)

	already_activated = true
	return true


func activate_targets() -> void:
	for node in targets:
		if ( 
				node is EnemyGroup
				and PlayerManager.checkpoint
				and not PlayerManager.checkpoint.enemy_groups_defeated.has(node.target_name)
		):
			continue
		node._activate(self)
