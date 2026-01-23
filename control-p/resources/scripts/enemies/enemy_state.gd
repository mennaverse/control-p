@abstract
class_name EnemyState
extends Resource


@export var state_name: String
@export var transitions: Array[EnemyStateTransition] = []


func _enter(_enemy: EnemyBase) -> void:
	pass


func _exit(_enemy: EnemyBase) -> void:
	pass


func _process(_enemy: EnemyBase, _delta: float) -> void:
	pass


func _physics_process(_enemy: EnemyBase, _delta: float) -> void:
	pass
