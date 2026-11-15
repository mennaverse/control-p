class_name CheckpointData


var health: float = 100.0
var position: Vector3 = Vector3.ZERO
var rotation: Vector3 = Vector3.ZERO
var scene_id: String = ""
var checkpoint_name: String = ""
var current_bullet_type: String = ""
var bullet_types_ammo: Dictionary = {} # Dictionary[StringName, int]
var keys_collected: Array = [] # Array[String]
var upgrades: Array = [] # Array[String]
var enemy_groups_defeated: Array = [] # Array[String]
var triggered_events: Array = [] # Array[String]
var states: Dictionary = {} # Dictionary[String, Dictionary]


func _init(_health: float, pos: Vector3, rot: Vector3, scene: String = "", name: String = "") -> void:
	health = _health
	position = pos
	rotation = rot
	scene_id = scene
	checkpoint_name = name


func reset() -> void:
	health = 100.0
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	bullet_types_ammo.clear()
	keys_collected.clear()
	upgrades.clear()
	enemy_groups_defeated.clear()
	triggered_events.clear()
	states.clear()


func to_dict() -> Dictionary:
	return {
		"health": health,
		"position": position,
		"rotation": rotation,
		"scene_id": scene_id,
		"checkpoint_name": checkpoint_name,
		"current_bullet_type": current_bullet_type,
		"bullet_types_ammo": bullet_types_ammo.duplicate_deep(),
		"keys_collected": keys_collected.duplicate(),
		"upgrades": upgrades.duplicate(),
		"enemy_groups_defeated": enemy_groups_defeated.duplicate_deep(),
		"triggered_events": triggered_events.duplicate_deep(),
		"states": states.duplicate_deep(),
	}


static func from_dict(data: Dictionary) -> CheckpointData:
	var checkpoint: CheckpointData = CheckpointData.new(
		data.get("health", 100.0),
		data.get("position", Vector3.ZERO),
		data.get("rotation", Vector3.ZERO),
		data.get("scene_id", ""),
		data.get("checkpoint_name", "")
	)

	checkpoint.current_bullet_type = data.get("current_bullet_type", "")
	checkpoint.bullet_types_ammo = data.get("bullet_types_ammo", {})
	checkpoint.keys_collected = data.get("keys_collected", [])
	checkpoint.upgrades = data.get("upgrades", [])
	checkpoint.enemy_groups_defeated = data.get("enemy_groups_defeated", [])
	checkpoint.triggered_events = data.get("triggered_events", [])
	checkpoint.states = data.get("states", {})

	return checkpoint
