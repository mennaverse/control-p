class_name BossStateNode
extends Node


@export var active: bool = false
@export var state_resource: BossState
@export var boss: Node = null


func _setup(_boss: Node, _state_resource: BossState) -> void:
    boss = _boss


func _enter() -> void:
    if state_resource:
        active = true
        state_resource._enter(boss)
        set_process(true)
        set_physics_process(true)


func _exit() -> void:
    if state_resource:
        active = false
        state_resource._exit(boss)
        set_process(false)
        set_physics_process(false)


func _physics_process(delta: float) -> void:
    if state_resource and boss and active:
        state_resource._physics_process(boss, delta)


func _process(delta: float) -> void:
    if state_resource and boss and active:
        state_resource._process(boss, delta)
