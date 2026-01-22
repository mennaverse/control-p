class_name StatusEffectInstance
extends RefCounted


var effect: StatusEffect
var target: Node
var elapsed: float = 0.0
var tick_timer: float = 0.0
var stacks: int = 1


func _init(_effect: StatusEffect, _target: Node) -> void:
	effect = _effect
	target = _target
