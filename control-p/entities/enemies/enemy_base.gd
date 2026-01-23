class_name EnemyBase
extends CharacterBody3D


signal target_changed(new_target: Node3D)


@export var enemy_type: EnemyType
@export var model: Node3D
@export var nav_agent: NavigationAgent3D
@export var state_machine: EnemyStateMachine
@export var sensor_runner: Node
@export var blackboard: Blackboard

var delta: float = 0.0


var target: Node3D:
	set(value):
		target = value
		target_changed.emit(value)


func _ready() -> void:
	blackboard = blackboard.duplicate_deep()
