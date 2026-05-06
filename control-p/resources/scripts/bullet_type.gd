class_name BulletType
extends Resource


@export_category("Settings")
@export var type: StringName = &"normal"
@export var available: bool = false
@export var infinite_ammo: bool = false
@export var max_ammo_amount: int = 50
@export var default_ammo_amount: int = 50

@export_category("References")
@export var shooting_arm_model: PackedScene
@export var bullet_model: PackedScene

@export_category("Combat")
@export var damage_base: float = 7.0
@export var damage_rules: Array[BulletDamageRule] = []
@export var boss_damage_rules: Array[BossBulletDamageRule] = []
@export var damage_multiplier: float = 1.0

var remaining_ammo: int


func get_damage_for_enemy(enemy_type: EnemyType) -> float:
	for rule in damage_rules:
		if rule.enemy_type == enemy_type:
			return damage_base * rule.multiplier + rule.damage
	
	return damage_base

func get_damage_for_boss(boss_type: BossType) -> float:
	for rule in boss_damage_rules:
		if rule.boss_type == boss_type:
			return damage_base * rule.multiplier + rule.damage
	
	return damage_base
