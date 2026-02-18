class_name EnemyGroup
extends Node3D


signal finished


@export var time_to_appear: float = 0.15

var enemies_left: int = 0
var enemies: Array[EnemyBase] = []


func _ready() -> void:
	add_to_group(&"activatables")
	
	for enemy in get_children():
		if enemy is EnemyBase:
			enemies_left += 1
			enemy.health.died.connect(_on_enemy_dead)
			enemy.enabled = false
			enemies.append(enemy)


func _activate(_activator: Activator) -> void:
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
		finished.emit()
		print("Enemy group finished")
		queue_free()
