extends Node


enum UpgradeNames {
	BULLET_TYPE_FLAME,
	BULLET_TYPE_DENSE,
	BULLET_TYPE_ELECTRIC,
	BODY_DOUBLE_JUMP,
	BODY_PARRY,
	BODY_GRENADE_LAUNCHER,
}


var upgrades: Dictionary[UpgradeNames, bool] = {
	UpgradeNames.BULLET_TYPE_FLAME: false,
	UpgradeNames.BULLET_TYPE_DENSE: false,
	UpgradeNames.BULLET_TYPE_ELECTRIC: false,
	UpgradeNames.BODY_DOUBLE_JUMP: false,
	UpgradeNames.BODY_PARRY: false,
	UpgradeNames.BODY_GRENADE_LAUNCHER: false,
}
var current_arm: Bullet.Types = Bullet.Types.NORMAL


func acquire_upgrade(upgrade: UpgradeNames) -> void:
	upgrades[upgrade] = true
