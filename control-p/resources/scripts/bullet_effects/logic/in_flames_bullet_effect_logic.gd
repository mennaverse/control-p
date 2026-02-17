class_name InFlamesBulletEffectLogic
extends StatusEffectLogic


@export var damage_per_tick: float = 1.0


func _on_apply(inst: StatusEffectInstance) -> void:
    var target: Node = inst.parent
    target.status_effect.apply(inst.effect)


func _on_tick(inst: StatusEffectInstance) -> void:
    var target: Node = inst.parent
    target.health.apply_damage(damage_per_tick * inst.stacks)


func _on_remove(_inst: StatusEffectInstance) -> void:
    pass
