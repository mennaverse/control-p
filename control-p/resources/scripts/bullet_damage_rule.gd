class_name BulletDamageRule
extends Resource


@export var bullet_type: BulletType
@export var multiplier: float = 1.0


func calculate_damage() -> float:
	return int(bullet_type.damage_base * multiplier)
