extends Node


signal upgraded(upgrade: Upgrade)
@warning_ignore("unused_signal")
signal alive_changed(alive: bool)
@warning_ignore("unused_signal")
signal boss_entered(bosses: Array[BossBase])
@warning_ignore("unused_signal")
signal boss_damage(boss: BossBase, current_health: float)
@warning_ignore("unused_signal")
signal boss_died(boss: BossBase)


@export var upgrades: Dictionary[Upgrade, bool] = {}
@export var mouse_sensitivity: float = 0.5
@export var analog_sensitivity: float = 150.0

var should_spawn_at_checkpoint: bool = false
var checkpoint: Vector3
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
	upgraded.emit(upgrade)


func lock_upgrade(upgrade: Upgrade) -> void:
	if upgrades.has(upgrade):
		upgrades[upgrade] = false


func has_upgrade(upgrade: Upgrade) -> bool:
	return upgrades[upgrade]


func _ready_filter_current_arm(bt: BulletType) -> bool:
	return bt.available
