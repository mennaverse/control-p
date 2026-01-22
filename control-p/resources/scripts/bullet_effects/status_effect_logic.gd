@abstract
class_name StatusEffectLogic
extends Resource

var original_values: Dictionary

@abstract
func _on_apply(inst: StatusEffectInstance) -> void

@abstract
func _on_tick(inst: StatusEffectInstance) -> void

@abstract
func _on_remove(inst: StatusEffectInstance) -> void
