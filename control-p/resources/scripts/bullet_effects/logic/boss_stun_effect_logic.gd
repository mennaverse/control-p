class_name BossStunEffectLogic
extends StatusEffectLogic


@export var stun_state: StringName = &"disabled"


func _on_apply(inst: StatusEffectInstance) -> void:
    var target: Node = inst.target
    if target and target.has_method("change_state"):
        target.change_state(stun_state)


func _on_tick(_inst: StatusEffectInstance) -> void:
    pass


func _on_remove(_inst: StatusEffectInstance) -> void:
    pass
