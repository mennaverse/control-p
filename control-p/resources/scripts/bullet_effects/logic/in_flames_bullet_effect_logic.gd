class_name InFlamesBulletEffectLogic
extends StatusEffectLogic


@export var damage_per_tick: float = 5.0


func _on_apply(_se: StatusEffectComponent) -> void:
	pass


func _on_tick(se: StatusEffectComponent, inst: StatusEffectInstance) -> void:
	var target: Node = se.object
	if target is EnemyBase:
		target.health.take_damage(damage_per_tick * inst.effect.multiplier)


func _on_remove(_se: StatusEffectComponent) -> void:
	pass
