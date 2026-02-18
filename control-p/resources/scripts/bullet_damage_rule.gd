class_name BulletDamageRule
extends Resource


@export var enemy_type: EnemyType
@export var damage: float = 10.0
@export var multiplier: float = 1.0


func calculate_damage() -> float:
    return damage * multiplier
