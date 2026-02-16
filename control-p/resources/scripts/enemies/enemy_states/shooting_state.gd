class_name ShootingState
extends EnemyState


@export var bullet_scene: PackedScene
@export var fire_rate: float = 1.0

var player: Player


func _enter(enemy: EnemyBase) -> void:
	if not player:
		player = enemy.get_tree().get_first_node_in_group(&"player")


func _process(enemy: EnemyBase, delta: float) -> void:
	if not player:
		return
	
	enemy.muzzle
