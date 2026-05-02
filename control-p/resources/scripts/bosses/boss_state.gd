@abstract
class_name BossState
extends Resource


@export var name: StringName


func _enter(_enemy: BossBase) -> void:
    pass


func _exit(_enemy: BossBase) -> void:
    pass


func _physics_process(_enemy: BossBase, _delta: float) -> void:
    pass


func _process(_enemy: BossBase, _delta: float) -> void:
    pass

