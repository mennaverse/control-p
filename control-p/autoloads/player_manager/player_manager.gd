extends Node


@warning_ignore("unused_signal")
signal enemy_hit()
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


@export var status_effects: Dictionary[BulletType, StatusEffectType] = {}
@export var possible_keys: Array[DoorKey] = []
@export var existing_upgrades: Array[Upgrade] = []
@export var default_upgrades: Array[Upgrade] = []
@export var upgrades: Array[Upgrade] = []
@export var mouse_sensitivity: float = 0.5
@export var analog_sensitivity: float = 150.0

var checkpoints_already_reached: Array[String] = []
var checkpoint: CheckpointData
var can_move: bool = true
var current_bullet_type: BulletType
var current_bullet_type_index: int = 0
var enemy_groups_defeated: Array = [] # Array[String]
var triggered_events: Array = [] # Array[String]
var states: Dictionary = {} # Dictionary[String, Dictionary]


func _ready() -> void:
	LevelManager.level_changed.connect(_on_level_changed)
	LevelManager.level_loaded.connect(_on_level_loaded)
	checkpoint_reached.connect(_on_checkpoint_reached)


func unlock_upgrade(upgrade: Upgrade) -> void:
	if not existing_upgrades.has(upgrade) or upgrades.has(upgrade):
		return
	
	upgrades.append(upgrade)
	upgraded.emit(upgrade)


func lock_upgrade(upgrade: Upgrade) -> void:
	if upgrades.has(upgrade):
		upgrades.erase(upgrade)


func reset_run() -> void:
	upgrades.clear()
	checkpoint = null
	current_bullet_type = null
	current_bullet_type_index = 0
	enemy_groups_defeated.clear()
	triggered_events.clear()
	states.clear()
	for bullet_type in get_bullet_types():
		if has_bullet_upgrade(bullet_type):
			bullet_type.remaining_ammo = bullet_type.default_ammo_amount

	for upgrade in default_upgrades:
		if not upgrades.has(upgrade):
			upgrades.append(upgrade)


func get_entity_state(entity_name: StringName) -> Dictionary:
	return states.get(String(entity_name), {})


func set_entity_state(entity_name: StringName, value: Dictionary) -> void:
	states[String(entity_name)] = value.duplicate(true) if value is Dictionary else {}


func has_entity_state(entity_name: StringName) -> bool:
	return states.has(String(entity_name))


func has_upgrade(upgrade: Upgrade) -> bool:
	return upgrades.has(upgrade)


func has_bullet_upgrade(bullet_type: BulletType) -> bool:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bullet_type:
				return true
	return false


func get_bullet_types() -> Array[BulletType]:
	var bullet_types: Array[BulletType] = []
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			bullet_types.append(upgrade.bullet_type)
	return bullet_types


func find_bullet_upgrade(bullet_type: BulletType) -> BulletUpgrade:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bullet_type:
				return upgrade
	return null


func find_bullet_upgrade_index(bullet_type: BulletType) -> int:
	for i in upgrades.size():
		var upgrade: Upgrade = upgrades[i]
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bullet_type:
				return i
	return -1


func _ready_filter_current_arm(bt: BulletType) -> bool:
	for upgrade in upgrades:
		if upgrade is BulletUpgrade:
			if upgrade.bullet_type == bt:
				return true
	return false


func _on_checkpoint_reached(_checkpoint: Checkpoint = null) -> void:
	set_checkpoint(_checkpoint)


func set_checkpoint(_checkpoint: Checkpoint = null) -> void:
	if _checkpoint:
		if not triggered_events.has(_checkpoint.checkpoint_name):
			triggered_events.append(_checkpoint.checkpoint_name)
		var checkpoint_dict: Dictionary = _checkpoint.instance_to_dict()
		checkpoint = CheckpointData.from_dict(checkpoint_dict)
	else:
		var player: Player = get_tree().get_first_node_in_group("player")
		if player:
			var checkpoint_dict: Dictionary = Checkpoint.to_dict(
				self,
				tr("Entry"),
				player.global_position,
				player.global_rotation
			)
			checkpoint = CheckpointData.from_dict(checkpoint_dict)


func _on_level_changed(from_restart: bool) -> void:
	if not from_restart:
		checkpoint = null

	if checkpoint:
		upgrades = existing_upgrades.filter(func(upgrade: Upgrade) -> bool:
			return checkpoint.upgrades.has(upgrade.name))

		enemy_groups_defeated = checkpoint.enemy_groups_defeated.duplicate_deep()
		triggered_events = checkpoint.triggered_events.duplicate_deep()
		states = checkpoint.states.duplicate_deep()

		current_bullet_type = null
		for bullet_type: BulletType in BulletManager.types:
			if has_bullet_upgrade(bullet_type):
				bullet_type.remaining_ammo = checkpoint.bullet_types_ammo[bullet_type.type]
				if checkpoint.current_bullet_type == bullet_type.type:
					current_bullet_type = bullet_type

		if not current_bullet_type:
			current_bullet_type = BulletManager.types[0] if not BulletManager.types.is_empty() else null
	else:
		for upgrade in default_upgrades:
			if not upgrades.has(upgrade):
				upgrades.append(upgrade)

		if from_restart:
			for bullet_type: BulletType in BulletManager.types:
				if has_bullet_upgrade(bullet_type):
					bullet_type.remaining_ammo = bullet_type.default_ammo_amount
		else:
			for bullet_type: BulletType in BulletManager.types:
				if has_bullet_upgrade(bullet_type) and bullet_type.remaining_ammo < bullet_type.default_ammo_amount:
					bullet_type.remaining_ammo = bullet_type.default_ammo_amount

		enemy_groups_defeated.clear()
		triggered_events.clear()
		states.clear()

	var bullet_types: Array[BulletType] = get_bullet_types()
	if current_bullet_type == null and not bullet_types.is_empty():
		current_bullet_type = bullet_types[0]

	
func _on_level_loaded(_from_restart: bool) -> void:
	if not checkpoint:
		set_checkpoint()
