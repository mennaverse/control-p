@tool
class_name EnemyGroup
extends Node3D


signal finished


@export var target_names: Array[String] = []
@export var time_to_appear: float = 0.15

var enemies_left: int = 0
var enemies: Array[EnemyBase] = []
var activated: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		target_names = []
		var group_names: PackedStringArray = "_".join(name.split("_").slice(2)).split(" ")
		for group_name in group_names:
			target_names.append(group_name)
		add_to_group(&"activatables", true)
		return

	if not target_names.is_empty() and PlayerManager.enemy_groups_defeated.has(target_names):
		queue_free()
		return
	
	for enemy in get_children():
		var enemy_base: EnemyBase = enemy.find_child("EnemyBase")
		if enemy_base is EnemyBase:
			enemies_left += 1
			enemy_base.health.died.connect(_on_enemy_dead)
			enemy_base.enabled = false
			enemies.append(enemy_base)


func _activate(_activator: Activator = null) -> void:
	if activated:
		return

	activated = true
	appear()


func appear() -> void:
	if enemies.is_empty():
		return
	
	for i in enemies.size():
		var enemy: EnemyBase = enemies[i]
		enemy.appear_timer.start(time_to_appear * enemy.order + 0.05)
		# TODO: Play sfx and vfx for appearing


func _on_enemy_dead() -> void:
	enemies_left = maxi(enemies_left - 1, 0)
	
	if enemies_left <= 0:
		if not target_names.is_empty():
			PlayerManager.enemy_groups_defeated.append(target_names)
		finished.emit()
		print("Enemy group finished")
		queue_free()
