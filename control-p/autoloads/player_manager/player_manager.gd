extends Node


@warning_ignore("unused_signal")
signal upgraded_bullet(bullet_type: BulletType)


@export var upgrades: Dictionary[Upgrade, bool] = {}

var can_move: bool = true
var current_arm: BulletType


func _ready() -> void:
	var arms: Array[BulletType] = BulletManager.types.filter(_ready_filter_current_arm)
	if not arms.is_empty():
		current_arm = arms[0]


func unlock_upgrade(upgrade: Upgrade) -> void:
	if not upgrades.has(upgrade):
		return
	
	upgrades[upgrade] = true


func lock_upgrade(upgrade: Upgrade) -> void:
	if upgrades.has(upgrade):
		upgrades[upgrade] = false


func has_upgrade(upgrade: Upgrade) -> bool:
	return upgrades[upgrade]


func _ready_filter_current_arm(bt: BulletType) -> bool:
	return bt.available
