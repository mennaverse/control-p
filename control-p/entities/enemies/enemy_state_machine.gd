class_name EnemyStateMachine
extends Node


@export var enemy: EnemyBase

var current_state: EnemyState


func _ready() -> void:
	var new_state: EnemyState = enemy.state_map.get(enemy.enemy_type.initial_state)
	if new_state:
		current_state = new_state
		current_state._enter(enemy)


func change_state(state_script: Script) -> void:
	if current_state:
		current_state._exit(enemy)
	
	current_state = enemy.state_map.get(state_script, DisabledState)
	current_state._enter(enemy)


func _process(delta: float) -> void:
	if current_state:
		current_state._process(enemy, delta)


func _physics_process(delta: float) -> void:
	if current_state:
		current_state._physics_process(enemy, delta)
