class_name BossStateNode
extends Node


var state_machine: BossStateMachine
var active: bool = false

var boss: BossBase


func _setup(_state_machine: BossStateMachine) -> void:
	state_machine = _state_machine
	boss = state_machine.boss
	_post_setup()


func _post_setup() -> void:
	pass


func _enter() -> void:
	active = true
	set_process(true)
	set_physics_process(true)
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
