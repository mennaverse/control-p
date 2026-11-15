@abstract
class_name StatusEffectLogic
extends Resource


@abstract
func _on_apply(se: StatusEffectComponent) -> void


@abstract
func _on_tick(se: StatusEffectComponent, inst: StatusEffectInstance) -> void


@abstract
func _on_remove(se: StatusEffectComponent) -> void
