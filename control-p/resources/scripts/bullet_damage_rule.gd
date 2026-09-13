class_name BulletDamageRule
extends Resource


@export var bullet_type: BulletType
@export var damage: float = 10.0
@export var multiplier: float = 1.0


func calculate_damage() -> float:
    return damage * multiplier
