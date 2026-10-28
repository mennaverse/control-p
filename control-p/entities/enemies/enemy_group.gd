@tool
class_name EnemyGroup
extends Node3D


signal finished


@export var receivers: String = ""
@export var receivers_array: Array[String] = []
@export var time_to_appear: float = 0.15

var enemies_left: int = 0
var enemies: Array[EnemyBase] = []
var activated: bool = false
var summoned: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		receivers_array = []
		var group_name: String = _group_name_from_node()
		receivers = group_name
		receivers_array.append(group_name)
		add_to_group(&"activatables", true)
		return

	if receivers_array.is_empty():
		receivers_array.append(_group_name_from_node())

	if is_defeated():
		queue_free()
		return

	for enemy in get_children():
		var enemy_base: EnemyBase = enemy.find_child("EnemyBase")
		if enemy_base is EnemyBase:
			if not summoned and DifficultyManager.current_difficulty not in enemy_base.diffs:
				enemy.queue_free()
				continue

			enemies_left += 1
			enemy_base.health.died.connect(_on_enemy_dead)
			enemy_base.enabled = false
			enemies.append(enemy_base)


func _group_name_from_node() -> String:
	return "_".join(name.split("_").slice(2))


func is_defeated() -> bool:
	for receiver: String in receivers_array:
		if not receiver.is_empty() and PlayerManager.enemy_groups_defeated.has(receiver):
			return true

	return false


func _activate(_activator: Activator = null) -> void:
	if activated:
		return

	activated = true
	appear()


func appear() -> void:
	if enemies.is_empty():
		_check_defeated()
		return
	
	for i in enemies.size():
		var enemy: EnemyBase = enemies[i]
		if enemy:
			enemy.appear_timer.start(time_to_appear * enemy.order + 0.05)


func _on_enemy_dead() -> void:
	enemies_left = maxi(enemies_left - 1, 0)
	_check_defeated()


func _check_defeated() -> void:
	if enemies_left <= 0:
		for receiver: String in receivers_array:
			if not receiver.is_empty() and not PlayerManager.enemy_groups_defeated.has(receiver):
				PlayerManager.enemy_groups_defeated.append(receiver)
		finished.emit()
		print("Enemy group finished")
		queue_free()
