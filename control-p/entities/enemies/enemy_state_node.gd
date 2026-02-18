class_name EnemyStateNode
extends Node


@export var active: bool = false
@export var state_resource: EnemyState
@export var enemy: Node = null


func _setup(_enemy: Node, _state_resource: EnemyState) -> void:
    enemy = _enemy
    state_resource = _state_resource


func _enter() -> void:
    if state_resource:
        active = true
        state_resource._enter(enemy)


func _exit() -> void:
    if state_resource:
        active = false
        state_resource._exit(enemy)


func _physics_process(delta: float) -> void:
    if state_resource and enemy and active:
        state_resource._physics_process(enemy, delta)


func _process(delta: float) -> void:
    if state_resource and enemy and active:
        state_resource._process(enemy, delta)
