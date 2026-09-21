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
signal checkpoint_reached(checkpoint: Checkpoint)


@export var existing_upgrades: Array[Upgrade] = []
@export var upgrades: Array[Upgrade] = []
@export var mouse_sensitivity: float = 0.5
@export var analog_sensitivity: float = 150.0

var checkpoint: CheckpointData
var can_move: bool = true
var current_arm: BulletType
var keys_collected: Array = [] # Array[String]
var enemy_groups_defeated: Array = [] # Array[String]
var triggered_events: Array = [] # Array[String]


func _ready() -> void:
	DeathScreen.restarted.connect(_on_restarted)
	checkpoint_reached.connect(_on_checkpoint_reached)
	var arms: Array[BulletType] = BulletManager.types.filter(_ready_filter_current_arm)
	if not arms.is_empty():
		current_arm = arms[0]


func unlock_upgrade(upgrade: Upgrade) -> void:
	if not upgrades.has(upgrade):
		return
	
	upgrades.append(upgrade)
	upgraded.emit(upgrade)


func lock_upgrade(upgrade: Upgrade) -> void:
	if upgrades.has(upgrade):
		upgrades.erase(upgrade)


func has_upgrade(upgrade: Upgrade) -> bool:
	return upgrades.has(upgrade)


func has_bullet_upgrade(bullet_type: BulletType) -> bool:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bullet_type:
				return true
	return false


func find_bullet_upgrade(bullet_type: BulletType) -> BulletUpgrade:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bullet_type:
				return upgrade
	return null


func _ready_filter_current_arm(bt: BulletType) -> bool:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bt:
				return true
	return false


func _on_checkpoint_reached(_checkpoint: Checkpoint) -> void:
	triggered_events.append(_checkpoint.target_name)
	var checkpoint_dict: Dictionary = _checkpoint.to_dict()
	checkpoint = CheckpointData.from_dict(checkpoint_dict)


func _on_restarted(_from_checkpoint: bool) -> void:
	if checkpoint:
		upgrades = existing_upgrades.filter(func(upgrade: Upgrade) -> bool:
			return checkpoint.upgrades.has(upgrade.name))
		keys_collected = checkpoint.keys_collected.duplicate_deep()
		enemy_groups_defeated = checkpoint.enemy_groups_defeated.duplicate_deep()
		triggered_events = checkpoint.triggered_events.duplicate_deep()
	else:
		upgrades.clear()
		keys_collected.clear()
		enemy_groups_defeated.clear()
		triggered_events.clear()
