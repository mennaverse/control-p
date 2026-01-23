class_name EnemyStateMachine
extends Node


@export var enemy: EnemyBase
@export var global_transitions: Array[EnemyStateTransition] = []

var current_state: EnemyState
var state_map: Dictionary[String, EnemyState] = {}


func _ready() -> void:
	for state in enemy.enemy_type.states:
		state_map[state.id] = state
	
	var new_state: EnemyState = state_map.get(enemy.enemy_type.initial_state_name)
	if new_state:
		current_state = new_state.duplicate_deep()
		current_state._enter(enemy)


func change_state(new_state: EnemyState) -> void:
	if current_state:
		current_state._exit(enemy)
	
	current_state = new_state.duplicate_deep()
	current_state._enter(enemy)


func _process(delta: float) -> void:
	if not current_state:
		return
	
	enemy.delta = delta
	
	current_state._process(enemy, delta)
	_evaluate_transitions()


func _physics_process(delta: float) -> void:
	if current_state:
		current_state._physics_process(enemy, delta)


func _evaluate_transitions() -> void:
	for t in current_state.transitions:
		if t.condition.evaluate(enemy):
			var next: EnemyState = state_map.get(t.next_state_name)
			if next:
				change_state(next)
			return
	
	for t in global_transitions:
		if t.condition.evaluate(enemy):
			var next: EnemyState = state_map.get(t.next_state_name)
			if next:
				change_state(next)
			return
