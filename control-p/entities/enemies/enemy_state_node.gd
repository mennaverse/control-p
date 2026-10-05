class_name EnemyStateNode
extends Node


@export var has_process: bool = true
@export var has_physics_process: bool = true

var enemy: Node3D
var state_machine: EnemyStateMachine
var active: bool = false


func _setup(_state_machine: EnemyStateMachine) -> void:
	state_machine = _state_machine
	enemy = state_machine.enemy
	set_process(false)
	set_physics_process(false)
	_post_setup()


func _post_setup() -> void:
	pass


func _enter() -> void:
	active = true
	set_process(has_process)
	set_physics_process(has_physics_process)
	_enter_state.call_deferred()


func _exit() -> void:
	active = false
	set_process(false)
	set_physics_process(false)
	_exit_state()


func _enter_state() -> void:
	pass


func _exit_state() -> void:
	pass


func _state_process(_delta: float) -> void:
	pass


func _state_physics_process(_delta: float) -> void:
	pass


func _process(delta: float) -> void:
	if active:
		_state_process(delta)


func _physics_process(delta: float) -> void:
	if active:
		_state_physics_process(delta)
