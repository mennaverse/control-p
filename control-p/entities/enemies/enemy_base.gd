class_name EnemyBase
extends CharacterBody3D


signal target_changed(new_target: Node3D)


const NAV_AGENT_FINISHED_SENSOR: String = "nav_agent_finished"
const POSITION_SENSOR: String = "position"
const TARGET_SENSOR: String = "target"
const TIME_SENSOR: String = "time"
const PLAYER_IN_VIEW_SENSOR: String = "player_in_view"


@export var enemy_type: EnemyType
@export var model: Node3D
@export var collision: CollisionShape3D
@export var nav_agent_path: NodePath
@export var state_machine: EnemyStateMachine
@export var sensor_runner: Node
@export var blackboard: Blackboard
@export var nav_agent: NavigationAgent3D


var target: Node3D:
	set(value):
		target = value
		target_changed.emit(value)


func _ready() -> void:
	blackboard = blackboard.duplicate_deep()
	nav_agent = get_node_or_null(nav_agent_path)
