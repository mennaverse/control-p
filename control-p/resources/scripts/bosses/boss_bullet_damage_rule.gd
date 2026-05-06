@abstract
class_name BossBulletDamageRule
extends Resource


@export var boss_type: BossType
@export var bullet_type: BulletType = null


func matches(target_boss_type: BossType, target_bullet_type: BulletType) -> bool:
	if boss_type and boss_type != target_boss_type:
		return false

	if bullet_type and bullet_type != target_bullet_type:
		return false

	return true


@abstract
func apply(_target_boss: BossBase, _bullet: Bullet) -> float
