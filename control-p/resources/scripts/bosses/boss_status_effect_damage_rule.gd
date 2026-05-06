class_name BossStatusEffectDamageRule
extends BossBulletDamageRule


@export var damage: float = 0.0
@export var multiplier: float = 1.0
@export var effects: Array[StatusEffect] = []


func apply(target_boss: BossBase, _bullet: Bullet) -> float:
	for effect in effects:
		if target_boss.status_effect and effect:
			target_boss.status_effect.apply(effect)

	return damage * multiplier
